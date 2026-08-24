import mongoose from 'mongoose';

export const CouponDiscountType = {
  PERCENTAGE: 'percentage',
  FIXED: 'fixed',
  FREE_SHIPPING: 'free_shipping',
} as const;

export type CouponDiscountTypeValue =
  (typeof CouponDiscountType)[keyof typeof CouponDiscountType];

export const CouponAppliesTo = {
  ALL: 'all',
  PRODUCTS: 'products',
  CATEGORIES: 'categories',
} as const;

export type CouponAppliesToValue =
  (typeof CouponAppliesTo)[keyof typeof CouponAppliesTo];

export type Coupon = {
  id: string;
  code: string;
  name: string;
  description?: string | null;
  discountType: CouponDiscountTypeValue;
  value: number; // percentage (0-100) or fixed amount (QAR); 0 for free_shipping
  maxDiscountCap?: number | null; // QAR cap for percentage
  totalUses?: number | null; // null/0 = unlimited
  usesPerCustomer: number;
  minOrder?: number | null; // QAR
  firstOrderOnly: boolean;
  startsAt?: Date | null;
  expiresAt?: Date | null;
  appliesTo: CouponAppliesToValue;
  productIds: mongoose.Types.ObjectId[];
  categoryIds: mongoose.Types.ObjectId[];
  brand: mongoose.Types.ObjectId; // owning vendor's brand
  isActive: boolean;
  usedCount: number;
  createdAt: Date;
  updatedAt: Date;
};

const couponSchema = new mongoose.Schema<Coupon>(
  {
    code: { type: String, required: true, unique: true, uppercase: true, trim: true },
    name: { type: String, required: true },
    description: { type: String, default: null },
    discountType: {
      type: String,
      enum: Object.values(CouponDiscountType),
      required: true,
    },
    value: { type: Number, default: 0, min: 0 },
    maxDiscountCap: { type: Number, default: null },
    totalUses: { type: Number, default: null },
    usesPerCustomer: { type: Number, default: 1 },
    minOrder: { type: Number, default: null },
    firstOrderOnly: { type: Boolean, default: false },
    startsAt: { type: Date, default: null },
    expiresAt: { type: Date, default: null },
    appliesTo: {
      type: String,
      enum: Object.values(CouponAppliesTo),
      default: CouponAppliesTo.ALL,
    },
    productIds: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Product' }],
    categoryIds: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Category' }],
    brand: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Brand',
      required: true,
      index: true,
    },
    isActive: { type: Boolean, default: true },
    usedCount: { type: Number, default: 0 },
  },
  { timestamps: true }
);

export const CouponModel = mongoose.model<Coupon>('Coupon', couponSchema);
