import {
  BrandModel,
  BrandSettlementModel,
  IssueModel,
  OrderModel,
} from '@/entities';
import {
  CommissionPlanType,
  CommissionRateByPlan,
} from '@/shared/constants/commission';
import { OrderStatus } from '@/shared/constants/orders';
import ApiError from '@/shared/errors/api-error';
import { Types } from 'mongoose';
import {
  calculateSettlementValues,
  roundMoney,
  settlementMonthRange,
} from './settlement-calculation';

type BankInput = {
  bankName: string;
  accountName: string;
  iban?: string;
  fawranNumber?: string;
  verified: boolean;
};

type SettlementOrder = {
  _id: Types.ObjectId;
  brand: Types.ObjectId;
  subtotal: number;
  commissionRate?: number;
  commissionAmount?: number;
  vendorPayout?: number;
  items: Array<{ quantity: number; priceAtPurchase: number }>;
};

class SettlementService {
  private async calculate(month: string) {
    const { start, end } = settlementMonthRange(month);
    const [brands, orders, paid] = await Promise.all([
      BrandModel.find()
        .select({
          name: 1,
          commissionPlan: 1,
          commissionRate: 1,
          commissionHistory: 1,
          bankDetails: 1,
        })
        .sort({ 'name.en.name': 1 })
        .lean(),
      OrderModel.find({
        status: OrderStatus.DELIVERED,
        deliveredAt: { $gte: start, $lt: end },
      })
        .select({
          brand: 1,
          subtotal: 1,
          commissionRate: 1,
          commissionAmount: 1,
          vendorPayout: 1,
          items: 1,
        })
        .lean<SettlementOrder[]>(),
      BrandSettlementModel.find({ month }).lean(),
    ]);

    const orderIds = orders.map(order => order._id);
    const refunds = orderIds.length
      ? await IssueModel.find({
          orderId: { $in: orderIds },
          status: 'resolved',
          resolution: 'refund',
          orderItemIndex: { $exists: true },
        })
          .select({ orderId: 1, orderItemIndex: 1 })
          .lean<Array<{ orderId: Types.ObjectId; orderItemIndex?: number }>>()
      : [];

    const paidByBrand = new Map(paid.map(row => [row.brand.toString(), row]));
    const ordersByBrand = new Map<string, SettlementOrder[]>();
    for (const order of orders) {
      const key = order.brand.toString();
      ordersByBrand.set(key, [...(ordersByBrand.get(key) ?? []), order]);
    }
    const orderById = new Map(orders.map(order => [order._id.toString(), order]));
    const refundByBrand = new Map<string, number>();
    const seenRefundLines = new Set<string>();
    for (const refund of refunds) {
      const index = refund.orderItemIndex;
      const order = orderById.get(refund.orderId.toString());
      if (order == null || index == null || order.items[index] == null) continue;
      const dedupeKey = `${refund.orderId}:${index}`;
      if (seenRefundLines.has(dedupeKey)) continue;
      seenRefundLines.add(dedupeKey);
      const item = order.items[index];
      const lineGross = item.priceAtPurchase * item.quantity;
      const rate = order.commissionRate ?? 0;
      const vendorDeduction = lineGross * (1 - rate);
      const brandKey = order.brand.toString();
      refundByBrand.set(
        brandKey,
        (refundByBrand.get(brandKey) ?? 0) + vendorDeduction
      );
    }

    return brands.map(brand => {
      const brandId = brand._id.toString();
      const frozen = paidByBrand.get(brandId);
      const brandOrders = ordersByBrand.get(brandId) ?? [];
      const values = calculateSettlementValues(
        brandOrders,
        refundByBrand.get(brandId) ?? 0
      );
      const bank = brand.bankDetails;
      const bankReady = Boolean(
        bank?.verified &&
          bank.bankName &&
          bank.accountName &&
          (bank.iban || bank.fawranNumber)
      );
      return {
        brandId,
        brandName: brand.name?.en?.name ?? brand.name?.ar?.name ?? 'Unknown brand',
        month,
        commissionPlan: brand.commissionPlan,
        commissionRate: brand.commissionRate,
        commissionHistory: (brand.commissionHistory ?? [])
          .map(change => ({
            plan: change.plan,
            rate: change.rate,
            effectiveAt: change.effectiveAt,
          }))
          .sort(
            (a, b) =>
              new Date(b.effectiveAt).getTime() -
              new Date(a.effectiveAt).getTime()
          ),
        orderCount: frozen?.orderCount ?? brandOrders.length,
        grossSales: frozen?.grossSales ?? values.grossSales,
        commissionAmount: frozen?.commissionAmount ?? values.commissionAmount,
        refundDeduction: frozen?.refundDeduction ?? values.refundDeduction,
        amountDue: frozen?.amountPaid ?? values.amountDue,
        status: frozen ? 'paid' : 'pending',
        bankReady,
        bankDetails: bank ?? { verified: false },
        transferReference: frozen?.transferReference,
        paidAt: frozen?.paidAt,
      };
    });
  }

  async list(month: string) {
    const settlements = await this.calculate(month);
    return {
      month,
      totals: {
        grossSales: roundMoney(settlements.reduce((sum, row) => sum + row.grossSales, 0)),
        commissionAmount: roundMoney(
          settlements.reduce((sum, row) => sum + row.commissionAmount, 0)
        ),
        refundDeduction: roundMoney(
          settlements.reduce((sum, row) => sum + row.refundDeduction, 0)
        ),
        amountDue: roundMoney(settlements.reduce((sum, row) => sum + row.amountDue, 0)),
      },
      settlements,
    };
  }

  async updateBank(brandId: string, input: BankInput) {
    const brand = await BrandModel.findByIdAndUpdate(
      brandId,
      { bankDetails: { ...input, updatedAt: new Date() } },
      { new: true, runValidators: true }
    );
    if (!brand) throw new ApiError('Brand not found', 404);
    return brand.bankDetails;
  }

  async updateCommission(
    brandId: string,
    plan: CommissionPlanType,
    adminId: string
  ) {
    const rate = CommissionRateByPlan[plan];
    const brand = await BrandModel.findByIdAndUpdate(
      brandId,
      {
        commissionPlan: plan,
        commissionRate: rate,
        $push: {
          commissionHistory: {
            plan,
            rate,
            effectiveAt: new Date(),
            changedBy: new Types.ObjectId(adminId),
          },
        },
      },
      { new: true, runValidators: true }
    );
    if (!brand) throw new ApiError('Brand not found', 404);
    return { plan: brand.commissionPlan, rate: brand.commissionRate };
  }

  async markPaid(
    brandId: string,
    input: { month: string; transferReference: string; paidAt?: string },
    adminId: string
  ) {
    const existing = await BrandSettlementModel.findOne({
      brand: new Types.ObjectId(brandId),
      month: input.month,
    });
    if (existing) throw new ApiError('This settlement is already paid', 409);
    const list = await this.calculate(input.month);
    const row = list.find(item => item.brandId === brandId);
    if (!row) throw new ApiError('Brand not found', 404);
    if (!row.bankReady) {
      throw new ApiError('Verify the brand bank details before marking paid', 400);
    }
    if (row.amountDue <= 0) throw new ApiError('There is no amount due', 400);
    const bank = row.bankDetails;
    const settlement = await BrandSettlementModel.create({
      brand: new Types.ObjectId(brandId),
      month: input.month,
      orderCount: row.orderCount,
      grossSales: row.grossSales,
      commissionAmount: row.commissionAmount,
      refundDeduction: row.refundDeduction,
      amountPaid: row.amountDue,
      status: 'paid',
      bankSnapshot: {
        bankName: bank.bankName,
        accountName: bank.accountName,
        iban: bank.iban,
        fawranNumber: bank.fawranNumber,
      },
      transferReference: input.transferReference,
      paidAt: input.paidAt ? new Date(input.paidAt) : new Date(),
      paidBy: new Types.ObjectId(adminId),
    });
    return settlement;
  }
}

export const settlementService = new SettlementService();
