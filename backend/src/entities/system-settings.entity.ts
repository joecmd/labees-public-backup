import mongoose from 'mongoose';

export type SystemSettings = {
  id: string;
  key: string;
  shippingFee: number;
  supportPhone: string;
  supportEmail: string;
  paymentMethods?: Array<{
    type: string;
    enabled: boolean;
  }>;
  notifications?: {
    channels?: {
      email?: boolean;
      push?: boolean;
      sms?: boolean;
    };
    templates?: {
      orderConfirmation?: boolean;
      statusUpdate?: boolean;
    };
  };
  createdAt: Date;
  updatedAt: Date;
};

const systemSettingsSchema = new mongoose.Schema<SystemSettings>(
  {
    key: {
      type: String,
      required: true,
      unique: true,
      default: 'platform',
      index: true,
    },
    shippingFee: {
      type: Number,
      required: true,
      default: 0,
      min: 0,
    },
    supportPhone: {
      type: String,
      required: true,
      default: '',
      trim: true,
    },
    supportEmail: {
      type: String,
      required: true,
      default: '',
      trim: true,
      lowercase: true,
    },
    paymentMethods: {
      type: [
        {
          type: {
            type: String,
            required: true,
          },
          enabled: {
            type: Boolean,
            default: true,
          },
        },
      ],
      default: [],
    },
    notifications: {
      channels: {
        email: { type: Boolean, default: true },
        push: { type: Boolean, default: true },
        sms: { type: Boolean, default: false },
      },
      templates: {
        orderConfirmation: { type: Boolean, default: true },
        statusUpdate: { type: Boolean, default: true },
      },
    },
  },
  {
    timestamps: true,
  }
);

export const SystemSettingsModel = mongoose.model<SystemSettings>(
  'SystemSettings',
  systemSettingsSchema
);
