import mongoose from 'mongoose';

export const VendorInvitationStatus = {
  PENDING: 'pending',
  CLAIMED: 'claimed',
  REVOKED: 'revoked',
} as const;

export type VendorInvitation = {
  fullName: string;
  email: string;
  phoneNumber: string;
  tokenHash: string;
  status: (typeof VendorInvitationStatus)[keyof typeof VendorInvitationStatus];
  expiresAt: Date;
  createdBy: mongoose.Types.ObjectId;
  claimedBy?: mongoose.Types.ObjectId;
  claimedAt?: Date;
  createdAt: Date;
  updatedAt: Date;
};

const vendorInvitationSchema = new mongoose.Schema<VendorInvitation>(
  {
    fullName: { type: String, required: true, trim: true },
    email: { type: String, required: true, lowercase: true, trim: true },
    phoneNumber: { type: String, required: true, trim: true },
    tokenHash: { type: String, required: true, unique: true },
    status: {
      type: String,
      enum: Object.values(VendorInvitationStatus),
      default: VendorInvitationStatus.PENDING,
      index: true,
    },
    expiresAt: { type: Date, required: true, index: { expireAfterSeconds: 0 } },
    createdBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    claimedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    claimedAt: { type: Date },
  },
  { timestamps: true }
);

vendorInvitationSchema.index({ email: 1, status: 1 });
vendorInvitationSchema.index({ phoneNumber: 1, status: 1 });

export const VendorInvitationModel = mongoose.model<VendorInvitation>(
  'VendorInvitation',
  vendorInvitationSchema
);
