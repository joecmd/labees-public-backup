import mongoose from 'mongoose';

export const VendorApplicationStatus = {
  PENDING: 'pending',
  APPROVED: 'approved',
  REJECTED: 'rejected',
} as const;

export const VendorVerificationMethod = {
  EMAIL: 'email',
  PHONE: 'phone',
} as const;

export type VendorApplication = {
  user: mongoose.Types.ObjectId;
  fullName: string;
  email: string;
  phoneNumber?: string;
  licenseNumber?: string;
  verificationMethod:
    | (typeof VendorVerificationMethod)['EMAIL']
    | (typeof VendorVerificationMethod)['PHONE'];
  firebaseUid: string;
  status:
    | (typeof VendorApplicationStatus)['PENDING']
    | (typeof VendorApplicationStatus)['APPROVED']
    | (typeof VendorApplicationStatus)['REJECTED'];
  reviewedBy?: mongoose.Types.ObjectId;
  reviewedAt?: Date;
  rejectionReason?: string;
  createdAt: Date;
  updatedAt: Date;
};

const vendorApplicationSchema = new mongoose.Schema<VendorApplication>(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      unique: true,
    },
    fullName: { type: String, required: true, trim: true },
    email: { type: String, required: true, lowercase: true, trim: true },
    phoneNumber: { type: String, trim: true },
    licenseNumber: { type: String, trim: true, maxlength: 120 },
    verificationMethod: {
      type: String,
      enum: Object.values(VendorVerificationMethod),
      required: true,
    },
    firebaseUid: { type: String, required: true },
    status: {
      type: String,
      enum: Object.values(VendorApplicationStatus),
      default: VendorApplicationStatus.PENDING,
      index: true,
    },
    reviewedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    reviewedAt: { type: Date },
    rejectionReason: { type: String, trim: true, maxlength: 500 },
  },
  { timestamps: true }
);

vendorApplicationSchema.index({ email: 1, status: 1 });
vendorApplicationSchema.index({ phoneNumber: 1, status: 1 });

export const VendorApplicationModel = mongoose.model<VendorApplication>(
  'VendorApplication',
  vendorApplicationSchema
);
