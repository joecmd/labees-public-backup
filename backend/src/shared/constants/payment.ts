export const PaymentMethod = {
  CASH_ON_DELIVERY: 'cash_on_delivery',
  CARD: 'card',
} as const;

export type PaymentMethodType =
  (typeof PaymentMethod)[keyof typeof PaymentMethod];

export const PaymentStatus = {
  PENDING: 'pending',
  PROCESSING: 'processing',
  PAID: 'paid',
  FAILED: 'failed',
  CANCELLED: 'cancelled',
  REFUNDED: 'refunded',
} as const;

export type PaymentStatusType =
  (typeof PaymentStatus)[keyof typeof PaymentStatus];

export const PaymentProvider = {
  COD: 'cod',
  MOCK_GATEWAY: 'mock_gateway',
} as const;

export type PaymentProviderType =
  (typeof PaymentProvider)[keyof typeof PaymentProvider];
