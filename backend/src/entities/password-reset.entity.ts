import mongoose from 'mongoose';

export type PasswordReset = {
  phoneNumber: string;
  user: mongoose.Types.ObjectId;
  codeHash: string;
  expiresAt: Date;
  attempts: number;
  verifiedAt?: Date;
  resetTokenHash?: string;
  resetTokenExpiresAt?: Date;
  consumedAt?: Date;
  createdAt: Date;
  updatedAt: Date;
};

const passwordResetSchema = new mongoose.Schema<PasswordReset>(
  {
    phoneNumber: { type: String, required: true, index: true },
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    codeHash: { type: String, required: true },
    expiresAt: { type: Date, required: true },
    attempts: { type: Number, default: 0 },
    verifiedAt: { type: Date },
    resetTokenHash: { type: String },
    resetTokenExpiresAt: { type: Date },
    consumedAt: { type: Date },
  },
  { timestamps: true }
);

passwordResetSchema.index(
  { expiresAt: 1 },
  { expireAfterSeconds: 24 * 60 * 60 }
);
passwordResetSchema.index({ user: 1, createdAt: -1 });

export const PasswordResetModel = mongoose.model<PasswordReset>(
  'PasswordReset',
  passwordResetSchema
);
