import { Payment } from '@/entities/payment.entity';
import { PaymentIntentResponse, PaymentResponse } from './payment.models';

type PaymentDocument = Payment & {
  _id: { toString(): string };
  order: { toString(): string };
  customer: { toString(): string };
};

export class PaymentMapper {
  static toResponse(payment: PaymentDocument): PaymentResponse {
    return {
      id: payment._id.toString(),
      orderId: payment.order.toString(),
      customerId: payment.customer.toString(),
      amount: payment.amount,
      currency: payment.currency,
      method: payment.method,
      status: payment.status,
      provider: payment.provider,
      providerTransactionId: payment.providerTransactionId,
      failureReason: payment.failureReason,
      paidAt: payment.paidAt,
      createdAt: payment.createdAt,
      updatedAt: payment.updatedAt,
    };
  }

  static toIntentResponse(
    payment: PaymentDocument,
    options?: {
      clientSecret?: string;
      requiresAction?: boolean;
    }
  ): PaymentIntentResponse {
    return {
      payment: this.toResponse(payment),
      clientSecret: options?.clientSecret,
      requiresAction: options?.requiresAction ?? false,
    };
  }
}
