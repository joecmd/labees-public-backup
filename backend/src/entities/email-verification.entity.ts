import mongoose from 'mongoose';

export type EmailVerification = {
  email: string;
  codeHash: string;
  expiresAt: Date;
  attempts: number;
  verifiedAt?: Date;
  verificationToken?: string;
  verificationTokenExpiresAt?: Date;
  consumedAt?: Date;
  createdAt: Date;
  updatedAt: Date;
};

const emailVerificationSchema = new mongoose.Schema<EmailVerification>(
  {
    email: { type: String, required: true, index: true },
    codeHash: { type: String, required: true },
    expiresAt: { type: Date, required: true },
    attempts: { type: Number, default: 0 },
    verifiedAt: { type: Date },
    verificationToken: { type: String },
    verificationTokenExpiresAt: { type: Date },
    consumedAt: { type: Date },
  },
  { timestamps: true }
);

emailVerificationSchema.index(
  { expiresAt: 1 },
  { expireAfterSeconds: 24 * 60 * 60 }
);
emailVerificationSchema.index({ email: 1, createdAt: -1 });

export const EmailVerificationModel = mongoose.model<EmailVerification>(
  'EmailVerification',
  emailVerificationSchema
);
