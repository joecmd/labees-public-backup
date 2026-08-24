import {
  PaymentMethodType,
  PaymentProviderType,
  PaymentStatusType,
} from '@/shared/constants/payment';

export type PaymentListQuery = {
  page?: number;
  limit?: number;
  status?: PaymentStatusType;
  method?: PaymentMethodType;
};

export type PaymentParams = {
  paymentId: string;
};

export type PaymentByOrderParams = {
  orderId: string;
};

export type CreatePaymentIntentRequest = {
  orderId: string;
  method: PaymentMethodType;
};

export type MarkPaymentPaidRequest = {
  providerTransactionId: string;
  paidAt?: Date;
};

export type MarkPaymentFailedRequest = {
  reason: string;
};

export type PaymentResponse = {
  id: string;
  orderId: string;
  customerId: string;
  amount: number;
  currency: string;
  method: PaymentMethodType;
  status: PaymentStatusType;
  provider: PaymentProviderType;
  providerTransactionId?: string;
  failureReason?: string;
  paidAt?: Date;
  createdAt: Date;
  updatedAt: Date;
};

export type PaymentListResponse = {
  payments: PaymentResponse[];
  pagination: {
    currentPage: number;
    totalPages: number;
    totalItems: number;
    limit: number;
  };
};

export type PaymentIntentResponse = {
  payment: PaymentResponse;
  clientSecret?: string;
  requiresAction: boolean;
};
