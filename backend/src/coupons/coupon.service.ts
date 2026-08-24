import { BrandModel } from '@/entities/brand.entity';
import { Coupon, CouponModel } from '@/entities/coupon.entity';
import { ProductModel } from '@/entities/product.entity';
import { OrderModel } from '@/entities/order.entity';
import { OrderStatus } from '@/shared/constants/orders';
import ApiError from '@/shared/errors/api-error';
import { Types } from 'mongoose';
import {
  CouponResponse,
  CreateCouponRequest,
  UpdateCouponRequest,
  ValidateCouponResponse,
  CouponCartLine,
} from './coupon.models';
import {
  couponDiscountAmount,
  eligibleCouponSubtotal,
  targetingSelectionError,
} from './coupon.logic';

class CouponService {
  /** Resolve the brand a vendor owns or is a member of; enforce couponsEnabled. */
  private async requireVendorBrand(userId: string): Promise<{
    brandId: Types.ObjectId;
    couponsEnabled: boolean;
  }> {
    const uid = new Types.ObjectId(userId);
    const brand = await BrandModel.findOne({
      $or: [{ owner: uid }, { members: uid }],
    })
      .select({ _id: 1, couponsEnabled: 1 })
      .lean<{ _id: Types.ObjectId; couponsEnabled?: boolean } | null>();
    if (!brand) throw new ApiError('No brand found for this vendor', 404);
    return {
      brandId: brand._id,
      couponsEnabled: brand.couponsEnabled ?? false,
    };
  }

  private toResponse(c: Record<string, unknown>): CouponResponse {
    return {
      id: String(c._id),
      code: c.code as string,
      name: c.name as string,
      description: (c.description as string) ?? null,
      discountType: c.discountType as CouponResponse['discountType'],
      value: c.value as number,
      maxDiscountCap: (c.maxDiscountCap as number) ?? null,
      totalUses: (c.totalUses as number) ?? null,
      usesPerCustomer: c.usesPerCustomer as number,
      minOrder: (c.minOrder as number) ?? null,
      firstOrderOnly: c.firstOrderOnly as boolean,
      startsAt: c.startsAt ? (c.startsAt as Date).toISOString() : null,
      expiresAt: c.expiresAt ? (c.expiresAt as Date).toISOString() : null,
      appliesTo: c.appliesTo as CouponResponse['appliesTo'],
      productIds: ((c.productIds as Types.ObjectId[]) ?? []).map(String),
      categoryIds: ((c.categoryIds as Types.ObjectId[]) ?? []).map(String),
      isActive: c.isActive as boolean,
      usedCount: (c.usedCount as number) ?? 0,
      createdAt: (c.createdAt as Date).toISOString(),
      updatedAt: (c.updatedAt as Date).toISOString(),
    };
  }

  private genCode(): string {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    let out = '';
    for (let i = 0; i < 12; i++) {
      out += chars[Math.floor(Math.random() * chars.length)];
    }
    return out;
  }

  private async validateTargeting(
    brandId: Types.ObjectId,
    appliesTo: string,
    productIds: string[],
    categoryIds: string[]
  ): Promise<void> {
    const selectionError = targetingSelectionError(
      appliesTo,
      productIds,
      categoryIds
    );
    if (selectionError) throw new ApiError(selectionError, 422);
    if (appliesTo === 'products') {
      const ownedCount = await ProductModel.countDocuments({
        _id: { $in: productIds.map(id => new Types.ObjectId(id)) },
        brand: brandId,
      });
      if (ownedCount !== new Set(productIds).size) {
        throw new ApiError(
          'Coupons can only target products owned by your store',
          422
        );
      }
    }
  }

  async listMine(userId: string): Promise<CouponResponse[]> {
    const { brandId } = await this.requireVendorBrand(userId);
    const coupons = await CouponModel.find({ brand: brandId })
      .sort({ createdAt: -1 })
      .lean();
    return coupons.map(c => this.toResponse(c));
  }

  async create(
    userId: string,
    data: CreateCouponRequest
  ): Promise<CouponResponse> {
    const { brandId, couponsEnabled } = await this.requireVendorBrand(userId);
    if (!couponsEnabled) {
      throw new ApiError(
        'Coupons are disabled for your store. Contact the admin to enable them.',
        403
      );
    }

    let code = (data.code ?? '').trim().toUpperCase();
    if (!code) code = this.genCode();
    const existing = await CouponModel.findOne({ code });
    if (existing) throw new ApiError('Coupon code already exists', 409);

    const appliesTo = data.appliesTo ?? 'all';
    const productIds = appliesTo === 'products' ? (data.productIds ?? []) : [];
    const categoryIds =
      appliesTo === 'categories' ? (data.categoryIds ?? []) : [];
    await this.validateTargeting(brandId, appliesTo, productIds, categoryIds);

    const coupon = await CouponModel.create({
      code,
      name: data.name,
      description: data.description ?? null,
      discountType: data.discountType,
      value: data.value ?? 0,
      maxDiscountCap: data.maxDiscountCap ?? null,
      totalUses: data.totalUses ?? null,
      usesPerCustomer: data.usesPerCustomer ?? 1,
      minOrder: data.minOrder ?? null,
      firstOrderOnly: data.firstOrderOnly ?? false,
      startsAt: data.startsAt ? new Date(data.startsAt) : null,
      expiresAt: data.expiresAt ? new Date(data.expiresAt) : null,
      appliesTo,
      productIds: productIds.map(id => new Types.ObjectId(id)),
      categoryIds: categoryIds.map(id => new Types.ObjectId(id)),
      brand: brandId,
      isActive: data.isActive ?? true,
    });
    return this.toResponse(coupon.toObject());
  }

  async update(
    userId: string,
    couponId: string,
    data: UpdateCouponRequest
  ): Promise<CouponResponse> {
    const { brandId } = await this.requireVendorBrand(userId);
    const existing = await CouponModel.findOne({
      _id: couponId,
      brand: brandId,
    }).lean<Coupon | null>();
    if (!existing) throw new ApiError('Coupon not found', 404);

    const appliesTo = data.appliesTo ?? existing.appliesTo;
    const productIds =
      appliesTo === 'products'
        ? (data.productIds ?? existing.productIds.map(String))
        : [];
    const categoryIds =
      appliesTo === 'categories'
        ? (data.categoryIds ?? existing.categoryIds.map(String))
        : [];
    await this.validateTargeting(brandId, appliesTo, productIds, categoryIds);
    const update: Record<string, unknown> = {};
    if (data.code !== undefined) update.code = data.code.trim().toUpperCase();
    if (data.name !== undefined) update.name = data.name;
    if (data.description !== undefined) update.description = data.description;
    if (data.discountType !== undefined)
      update.discountType = data.discountType;
    if (data.value !== undefined) update.value = data.value;
    if (data.maxDiscountCap !== undefined)
      update.maxDiscountCap = data.maxDiscountCap;
    if (data.totalUses !== undefined) update.totalUses = data.totalUses;
    if (data.usesPerCustomer !== undefined)
      update.usesPerCustomer = data.usesPerCustomer;
    if (data.minOrder !== undefined) update.minOrder = data.minOrder;
    if (data.firstOrderOnly !== undefined)
      update.firstOrderOnly = data.firstOrderOnly;
    if (data.startsAt !== undefined)
      update.startsAt = data.startsAt ? new Date(data.startsAt) : null;
    if (data.expiresAt !== undefined)
      update.expiresAt = data.expiresAt ? new Date(data.expiresAt) : null;
    update.appliesTo = appliesTo;
    update.productIds = productIds.map(id => new Types.ObjectId(id));
    update.categoryIds = categoryIds.map(id => new Types.ObjectId(id));
    if (data.isActive !== undefined) update.isActive = data.isActive;

    // Scope the update to THIS vendor's brand so a vendor can't edit another's.
    const coupon = await CouponModel.findOneAndUpdate(
      { _id: couponId, brand: brandId },
      update,
      { new: true }
    ).lean();
    if (!coupon) throw new ApiError('Coupon not found', 404);
    return this.toResponse(coupon);
  }

  async delete(userId: string, couponId: string): Promise<void> {
    const { brandId } = await this.requireVendorBrand(userId);
    const res = await CouponModel.findOneAndDelete({
      _id: couponId,
      brand: brandId,
    });
    if (!res) throw new ApiError('Coupon not found', 404);
  }

  /** Customer-facing: validate a code against a cart and compute the discount. */
  async validate(
    code: string,
    cartTotal: number,
    productIds: string[],
    cartLines: CouponCartLine[] = [],
    customerId?: string
  ): Promise<ValidateCouponResponse> {
    const coupon = await CouponModel.findOne({
      code: code.trim().toUpperCase(),
    }).lean<Coupon | null>();

    const fail = (reason: string): ValidateCouponResponse => ({
      valid: false,
      discountAmount: 0,
      freeShipping: false,
      reason,
    });

    if (!coupon) return fail('Invalid coupon code');
    if (!coupon.isActive) return fail('This coupon is not active');

    const now = Date.now();
    if (coupon.startsAt && new Date(coupon.startsAt).getTime() > now)
      return fail('This coupon is not active yet');
    if (coupon.expiresAt && new Date(coupon.expiresAt).getTime() < now)
      return fail('This coupon has expired');
    if (
      coupon.totalUses &&
      coupon.totalUses > 0 &&
      coupon.usedCount >= coupon.totalUses
    )
      return fail('This coupon has reached its usage limit');
    if (coupon.minOrder && cartTotal < coupon.minOrder)
      return fail(`Minimum order of ${coupon.minOrder} QAR required`);

    if (customerId && coupon.firstOrderOnly) {
      const previousOrders = await OrderModel.countDocuments({
        customer: new Types.ObjectId(customerId),
        status: { $ne: OrderStatus.CANCELLED },
      });
      if (previousOrders > 0) return fail('This coupon is for first orders only');
    }

    if (customerId && coupon.usesPerCustomer > 0) {
      const customerUses = await OrderModel.countDocuments({
        customer: new Types.ObjectId(customerId),
        freeShippingCouponCode: coupon.code,
        status: { $ne: OrderStatus.CANCELLED },
      });
      if (customerUses >= coupon.usesPerCustomer) {
        return fail('You have reached the usage limit for this coupon');
      }
    }

    const couponBrandId = String(coupon.brand);
    const allowedProducts = new Set(coupon.productIds.map(String));
    const eligibleSubtotal = eligibleCouponSubtotal({
      appliesTo: coupon.appliesTo,
      couponBrandId,
      productIds: coupon.productIds.map(String),
      categoryIds: coupon.categoryIds.map(String),
      cartLines,
    });

    // productIds is retained only for backward-compatible product matching.
    const legacyProductMatch =
      coupon.appliesTo === 'products' &&
      productIds.some(id => allowedProducts.has(id));
    if (
      cartLines.length > 0 &&
      eligibleSubtotal <= 0 &&
      !legacyProductMatch
    ) {
      return fail('This coupon does not apply to items in your cart');
    }

    if (coupon.discountType === 'free_shipping') {
      return { valid: true, discountAmount: 0, freeShipping: true };
    }

    const discountBase =
      cartLines.length > 0
        ? eligibleSubtotal
        : coupon.appliesTo === 'products' && legacyProductMatch
          ? cartTotal
          : coupon.appliesTo === 'all'
            ? cartTotal
            : 0;
    const discount = couponDiscountAmount({
      discountType: coupon.discountType,
      value: coupon.value,
      eligibleSubtotal: discountBase,
      maxDiscountCap: coupon.maxDiscountCap,
    });
    return {
      valid: true,
      discountAmount: discount,
      freeShipping: false,
    };
  }

  /** Admin: enable/disable the coupon feature for a vendor (by brand-owner user id). */
  async setCouponsEnabled(
    brandOwnerId: string,
    enabled: boolean
  ): Promise<void> {
    const uid = new Types.ObjectId(brandOwnerId);
    const res = await BrandModel.updateOne(
      { $or: [{ owner: uid }, { members: uid }] },
      { $set: { couponsEnabled: enabled } }
    );
    if (res.matchedCount === 0)
      throw new ApiError('No brand found for this vendor', 404);
  }
}

export const couponService = new CouponService();
