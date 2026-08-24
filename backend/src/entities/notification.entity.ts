import mongoose from 'mongoose';

export const NotificationSectionType = {
  FOLLOWED_BRANDS: 'followed_brands',
  SYSTEM_UPDATES: 'system_updates',
} as const;

export type NotificationSectionTypeValue =
  (typeof NotificationSectionType)[keyof typeof NotificationSectionType];

export const NotificationCtaTargetType = {
  BRAND: 'brand',
  PRODUCT: 'product',
  CATEGORY: 'category',
  ORDER: 'order',
  URL: 'url',
  NONE: 'none',
} as const;

export type NotificationCtaTargetTypeValue =
  (typeof NotificationCtaTargetType)[keyof typeof NotificationCtaTargetType];

export type Notification = {
  id: string;
  user: mongoose.Types.ObjectId;
  sectionType: NotificationSectionTypeValue;
  title: string;
  body: string;
  cta: {
    label: string;
    targetType: NotificationCtaTargetTypeValue;
    targetId?: string;
  };
  imageUrl?: string | null;
  isRead: boolean;
  readAt?: Date;
  createdAt: Date;
  updatedAt: Date;
};

const notificationSchema = new mongoose.Schema<Notification>(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    sectionType: {
      type: String,
      enum: Object.values(NotificationSectionType),
      required: true,
    },
    title: {
      type: String,
      required: true,
      trim: true,
      maxlength: 200,
    },
    body: {
      type: String,
      required: true,
      trim: true,
      maxlength: 1000,
    },
    cta: {
      label: { type: String, required: true, trim: true, maxlength: 100 },
      targetType: {
        type: String,
        enum: Object.values(NotificationCtaTargetType),
        required: true,
      },
      targetId: { type: String, trim: true },
    },
    imageUrl: {
      type: String,
      default: null,
      trim: true,
    },
    isRead: {
      type: Boolean,
      default: false,
      index: true,
    },
    readAt: {
      type: Date,
    },
  },
  {
    timestamps: true,
  }
);

notificationSchema.index({ user: 1, sectionType: 1, isRead: 1, createdAt: -1 });
notificationSchema.index({ user: 1, createdAt: -1 });

export const NotificationModel = mongoose.model<Notification>(
  'Notification',
  notificationSchema
);
