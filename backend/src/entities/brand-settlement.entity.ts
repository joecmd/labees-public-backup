import mongoose from 'mongoose';

export type SettlementBankSnapshot = {
  bankName: string;
  accountName: string;
  iban?: string;
  fawranNumber?: string;
};

export type BrandSettlement = {
  id: string;
  brand: mongoose.Types.ObjectId;
  month: string;
  orderCount: number;
  grossSales: number;
  commissionAmount: number;
  refundDeduction: number;
  amountPaid: number;
  status: 'paid';
  bankSnapshot: SettlementBankSnapshot;
  transferReference: string;
  paidAt: Date;
  paidBy: mongoose.Types.ObjectId;
  createdAt: Date;
  updatedAt: Date;
};

const schema = new mongoose.Schema<BrandSettlement>(
  {
    brand: { type: mongoose.Schema.Types.ObjectId, ref: 'Brand', required: true },
    month: { type: String, required: true },
    orderCount: { type: Number, required: true },
    grossSales: { type: Number, required: true },
    commissionAmount: { type: Number, required: true },
    refundDeduction: { type: Number, required: true },
    amountPaid: { type: Number, required: true },
    status: { type: String, enum: ['paid'], required: true, default: 'paid' },
    bankSnapshot: {
      bankName: { type: String, required: true },
      accountName: { type: String, required: true },
      iban: { type: String },
      fawranNumber: { type: String },
    },
    transferReference: { type: String, required: true, trim: true },
    paidAt: { type: Date, required: true },
    paidBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  },
  { timestamps: true }
);

schema.index({ brand: 1, month: 1 }, { unique: true });

export const BrandSettlementModel = mongoose.model<BrandSettlement>(
  'BrandSettlement',
  schema
);
