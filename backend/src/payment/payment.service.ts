import { OrderModel, PaymentModel } from '@/entities';
import {
  PaymentMethod,
  PaymentProvider,
  PaymentStatus,
} from '@/shared/constants/payment';
import ApiError from '@/shared/errors/api-error';
import { Types } from 'mongoose';
import { PaymentMapper } from './payment.mapper';
import {
  CreatePaymentIntentRequest,
  MarkPaymentFailedRequest,
  MarkPaymentPaidRequest,
  PaymentIntentResponse,
  PaymentListQuery,
  PaymentListResponse,
  PaymentResponse,
} from './payment.models';

type PaymentDocument = {
  _id: Types.ObjectId;
  order: Types.ObjectId;
  customer: Types.ObjectId;
  amount: number;
  currency: string;
  method: (typeof PaymentMethod)[keyof typeof PaymentMethod];
  status: (typeof PaymentStatus)[keyof typeof PaymentStatus];
  provider: (typeof PaymentProvider)[keyof typeof PaymentProvider];
  providerTransactionId?: string;
  failureReason?: string;
  paidAt?: Date;
  createdAt: Date;
  updatedAt: Date;
};

type OrderProjection = {
  _id: Types.ObjectId;
  customer: Types.ObjectId;
  total: number;
};

type PaymentMutableDocument = {
  status: (typeof PaymentStatus)[keyof typeof PaymentStatus];
  providerTransactionId?: string;
  failureReason?: string;
  paidAt?: Date;
  save(): Promise<void>;
  toObject(): PaymentDocument;
};

class PaymentService {
  async listUserPayments(
    userId: string,
    query: PaymentListQuery
  ): Promise<PaymentListResponse> {
    const page = query.page || 1;
    const limit = query.limit || 20;
    const skip = (page - 1) * limit;

    const filter: Record<string, unknown> = {
      customer: new Types.ObjectId(userId),
    };

    if (query.status) filter.status = query.status;
    if (query.method) filter.method = query.method;

    const [payments, totalItems] = await Promise.all([
      PaymentModel.find(filter)
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit)
        .lean<PaymentDocument[]>(),
      PaymentModel.countDocuments(filter),
    ]);

    return {
      payments: payments.map(payment =>
        PaymentMapper.toResponse(payment as never)
      ),
      pagination: {
        currentPage: page,
        totalPages: Math.ceil(totalItems / limit),
        totalItems,
        limit,
      },
    };
  }

  async getUserPayment(
    userId: string,
    paymentId: string
  ): Promise<PaymentResponse> {
    const payment = await PaymentModel.findOne({
      _id: new Types.ObjectId(paymentId),
      customer: new Types.ObjectId(userId),
    }).lean<PaymentDocument | null>();

    if (!payment) {
      throw new ApiError('Payment not found', 404);
    }

    return PaymentMapper.toResponse(payment as never);
  }

  async getPaymentByOrder(
    userId: string,
    orderId: string
  ): Promise<PaymentResponse> {
    const payment = await PaymentModel.findOne({
      order: new Types.ObjectId(orderId),
      customer: new Types.ObjectId(userId),
    }).lean<PaymentDocument | null>();

    if (!payment) {
      throw new ApiError('Payment not found for this order', 404);
    }

    return PaymentMapper.toResponse(payment as never);
  }

  async createPaymentIntent(
    userId: string,
    data: CreatePaymentIntentRequest
  ): Promise<PaymentIntentResponse> {
    const order = await OrderModel.findOne({
      _id: new Types.ObjectId(data.orderId),
      customer: new Types.ObjectId(userId),
    })
      .select({ _id: 1, customer: 1, total: 1 })
      .lean<OrderProjection | null>();

    if (!order) {
      throw new ApiError('Order not found', 404);
    }

    const existingPayment = await PaymentModel.findOne({
      order: order._id,
    }).lean<PaymentDocument | null>();

    if (existingPayment) {
      if (existingPayment.status === PaymentStatus.PAID) {
        throw new ApiError('Order is already paid', 409);
      }

      if (
        existingPayment.status === PaymentStatus.PENDING ||
        existingPayment.status === PaymentStatus.PROCESSING
      ) {
        return PaymentMapper.toIntentResponse(existingPayment as never, {
          clientSecret:
            existingPayment.method === PaymentMethod.CARD
              ? `pi_${existingPayment._id.toString()}_secret_mock`
              : undefined,
          requiresAction: existingPayment.method === PaymentMethod.CARD,
        });
      }
    }

    const provider = PaymentProvider.MOCK_GATEWAY;
    const status = PaymentStatus.PROCESSING;

    const createdPayment = await PaymentModel.create({
      order: order._id,
      customer: order.customer,
      amount: order.total,
      currency: 'EGP',
      method: data.method,
      status,
      provider,
      metadata: {
        createdFrom: 'payment_intent',
      },
    });

    return PaymentMapper.toIntentResponse(createdPayment as never, {
      clientSecret: `pi_${createdPayment._id.toString()}_secret_mock`,
      requiresAction: true,
    });
  }

  async markPaymentPaid(
    userId: string,
    paymentId: string,
    data: MarkPaymentPaidRequest
  ): Promise<PaymentResponse> {
    const payment = (await PaymentModel.findOne({
      _id: new Types.ObjectId(paymentId),
      customer: new Types.ObjectId(userId),
    })) as unknown as PaymentMutableDocument | null;

    if (!payment) {
      throw new ApiError('Payment not found', 404);
    }

    if (payment.status === PaymentStatus.PAID) {
      return PaymentMapper.toResponse(payment.toObject() as never);
    }

    if (
      payment.status === PaymentStatus.CANCELLED ||
      payment.status === PaymentStatus.REFUNDED
    ) {
      throw new ApiError(
        `Cannot mark payment as paid from ${payment.status}`,
        422
      );
    }

    payment.status = PaymentStatus.PAID;
    payment.providerTransactionId = data.providerTransactionId;
    payment.paidAt = data.paidAt || new Date();
    payment.failureReason = undefined;

    await payment.save();

    return PaymentMapper.toResponse(payment.toObject() as never);
  }

  async markPaymentFailed(
    userId: string,
    paymentId: string,
    data: MarkPaymentFailedRequest
  ): Promise<PaymentResponse> {
    const payment = (await PaymentModel.findOne({
      _id: new Types.ObjectId(paymentId),
      customer: new Types.ObjectId(userId),
    })) as unknown as PaymentMutableDocument | null;

    if (!payment) {
      throw new ApiError('Payment not found', 404);
    }

    if (payment.status === PaymentStatus.PAID) {
      throw new ApiError('Cannot fail an already paid payment', 422);
    }

    payment.status = PaymentStatus.FAILED;
    payment.failureReason = data.reason;

    await payment.save();

    return PaymentMapper.toResponse(payment.toObject() as never);
  }
}

export const paymentService = new PaymentService();
