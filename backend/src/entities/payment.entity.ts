import {
  PaymentMethod,
  PaymentMethodType,
  PaymentProvider,
  PaymentProviderType,
  PaymentStatus,
  PaymentStatusType,
} from '@/shared/constants/payment';
import mongoose from 'mongoose';

export type Payment = {
  id: string;
  order: mongoose.Types.ObjectId;
  customer: mongoose.Types.ObjectId;
  amount: number;
  currency: string;
  method: PaymentMethodType;
  status: PaymentStatusType;
  provider: PaymentProviderType;
  providerTransactionId?: string;
  failureReason?: string;
  paidAt?: Date;
  metadata?: Record<string, unknown>;
  createdAt: Date;
  updatedAt: Date;
};

const paymentSchema = new mongoose.Schema<Payment>(
  {
    order: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Order',
      required: true,
      unique: true,
      index: true,
    },
    customer: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    amount: {
      type: Number,
      required: true,
      min: 0,
    },
    currency: {
      type: String,
      required: true,
      trim: true,
      uppercase: true,
      default: 'EGP',
    },
    method: {
      type: String,
      enum: Object.values(PaymentMethod),
      required: true,
    },
    status: {
      type: String,
      enum: Object.values(PaymentStatus),
      required: true,
      default: PaymentStatus.PENDING,
      index: true,
    },
    provider: {
      type: String,
      enum: Object.values(PaymentProvider),
      required: true,
      default: PaymentProvider.MOCK_GATEWAY,
    },
    providerTransactionId: {
      type: String,
      trim: true,
      index: true,
    },
    failureReason: {
      type: String,
      trim: true,
      maxlength: 500,
    },
    paidAt: {
      type: Date,
    },
    metadata: {
      type: mongoose.Schema.Types.Mixed,
      default: {},
    },
  },
  {
    timestamps: true,
  }
);

paymentSchema.index({ customer: 1, createdAt: -1 });

export const PaymentModel = mongoose.model<Payment>('Payment', paymentSchema);
