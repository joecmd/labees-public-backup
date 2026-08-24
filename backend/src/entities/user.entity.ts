import { appConfig } from '@/app.config';
import { UserGender, UserRoles } from '@/shared/constants/user';
import bcrypt from 'bcrypt';
import mongoose from 'mongoose';

export type User = {
  id: string;
  fullName: string;
  firstName?: string;
  lastName?: string;
  email: string;
  password: string;
  avatarUrl?: string;
  gender: (typeof UserGender)[keyof typeof UserGender];
  role: (typeof UserRoles)[keyof typeof UserRoles];
  isSuspended: boolean;
  suspendedAt?: Date;
  suspendedBy?: mongoose.Types.ObjectId;
  suspensionReason?: string;
  dob: Date;
  phoneNumber: string;
  accountStatus: 'pending' | 'active' | 'rejected';
  notificationSettings: {
    general: boolean;
    orderUpdates: boolean;
    newProductAlerts: boolean;
    deliveryUpdates: boolean;
  };
  // Per-event notification preferences for vendors (managed in the dashboard
  // Store Settings → Notifications section). Each flag gates one alert type.
  notificationPreferences?: {
    newOrder: boolean;
    orderCancelled: boolean;
    customOrder: boolean;
    refundRequest: boolean;
    productListingStatus: boolean;
    paymentScheduled: boolean;
    paymentCompleted: boolean;
    newReview: boolean;
    weeklySummary: boolean;
    monthlySummary: boolean;
  };
  // Registered FCM device tokens for push (Stage 2.3). One user may have several
  // devices; tokens are pruned when FCM reports them unregistered.
  fcmTokens: string[];
  createdAt: Date;
  updatedAt: Date;
};

const userSchema = new mongoose.Schema<User>(
  {
    fullName: { type: String, required: true },
    firstName: { type: String, trim: true, maxlength: 50 },
    lastName: { type: String, trim: true, maxlength: 50 },
    email: { type: String, required: true, unique: true },
    password: { type: String, required: true },
    avatarUrl: { type: String },
    gender: { type: String, enum: Object.values(UserGender), required: true },
    role: {
      type: String,
      enum: Object.values(UserRoles),
      default: UserRoles.CUSTOMER,
    },
    isSuspended: { type: Boolean, default: false, index: true },
    suspendedAt: { type: Date },
    suspendedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    suspensionReason: { type: String, trim: true, maxlength: 500 },
    dob: { type: Date, required: true },
    phoneNumber: { type: String, required: true },
    accountStatus: {
      type: String,
      enum: ['pending', 'active', 'rejected'],
      default: 'active',
      index: true,
    },
    notificationSettings: {
      general: { type: Boolean, default: true },
      orderUpdates: { type: Boolean, default: true },
      newProductAlerts: { type: Boolean, default: true },
      deliveryUpdates: { type: Boolean, default: false },
    },
    notificationPreferences: {
      newOrder: { type: Boolean, default: true },
      orderCancelled: { type: Boolean, default: true },
      customOrder: { type: Boolean, default: true },
      refundRequest: { type: Boolean, default: true },
      productListingStatus: { type: Boolean, default: true },
      paymentScheduled: { type: Boolean, default: true },
      paymentCompleted: { type: Boolean, default: true },
      newReview: { type: Boolean, default: true },
      weeklySummary: { type: Boolean, default: true },
      monthlySummary: { type: Boolean, default: true },
    },
    fcmTokens: { type: [String], default: [] },
    createdAt: { type: Date, default: Date.now },
    updatedAt: { type: Date, default: Date.now },
  },
  { timestamps: true }
);

userSchema.pre('save', function (next) {
  if (!this.isModified('password')) return next();
  this.password = bcrypt.hashSync(this.password, appConfig.hashing.saltRounds);
  next();
});

export const UserModel = mongoose.model<User>('User', userSchema);
