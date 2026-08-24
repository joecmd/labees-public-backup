import mongoose from 'mongoose';
import {
  CommissionPlanType,
  DEFAULT_COMMISSION_PLAN,
  DEFAULT_COMMISSION_RATE,
} from '@/shared/constants/commission';
import { LocalizedContent } from './category.entity';

export type BrandSection = {
  _id: mongoose.Types.ObjectId;
  title: string;
  description?: string;
  productIds: mongoose.Types.ObjectId[];
  displayOrder: number;
  isActive: boolean;
  createdAt: Date;
  updatedAt: Date;
};

export type BrandContact = {
  phone?: string;
  email?: string;
  whatsapp?: string;
};

export type BrandLocation = {
  address?: string;
  city?: string;
  country?: string;
  coordinates?: {
    lat: number;
    lng: number;
  };
};

export type BrandSocialLink = {
  platform: string;
  url: string;
};

export type BrandBankDetails = {
  bankName?: string;
  accountName?: string;
  iban?: string;
  fawranNumber?: string;
  verified: boolean;
  updatedAt?: Date;
};

export type BrandCommissionHistory = {
  plan: CommissionPlanType;
  rate: number;
  effectiveAt: Date;
  changedBy: mongoose.Types.ObjectId;
};

export type Brand = {
  id: string;
  name: LocalizedContent;
  description?: LocalizedContent;
  imageUrl?: string;
  logoUrl?: string;
  coverUrl?: string;
  contact?: BrandContact;
  location?: BrandLocation;
  socialLinks?: BrandSocialLink[];
  onboardingComplete?: boolean;
  isShowcase: boolean;
  owner: mongoose.Types.ObjectId;
  members: mongoose.Types.ObjectId[];
  categories: mongoose.Types.ObjectId[];
  sections: BrandSection[];
  // Commission plan assigned to this vendor. `commissionRate` is the fractional
  // cut (0.10 = 10%) the platform takes on the product subtotal of delivered
  // orders; `commissionPlan` is the human-facing tier label.
  commissionPlan: CommissionPlanType;
  commissionRate: number;
  commissionHistory: BrandCommissionHistory[];
  bankDetails?: BrandBankDetails;
  // Admin-controlled: whether this vendor may create coupons/discounts.
  couponsEnabled: boolean;
  createdAt: Date;
  updatedAt: Date;
};

// Schema for localized content (reuse from category)
const localizedContentSchema = new mongoose.Schema(
  {
    en: {
      name: { type: String, required: true, trim: true },
      description: { type: String, trim: true },
    },
    ar: {
      name: { type: String, required: true, trim: true },
      description: { type: String, trim: true },
    },
  },
  { _id: false }
);

const brandContactSchema = new mongoose.Schema(
  {
    phone: { type: String, trim: true },
    email: { type: String, trim: true },
    whatsapp: { type: String, trim: true },
  },
  { _id: false }
);

const brandLocationSchema = new mongoose.Schema(
  {
    address: { type: String, trim: true },
    city: { type: String, trim: true },
    country: { type: String, trim: true },
    coordinates: {
      type: new mongoose.Schema(
        {
          lat: { type: Number },
          lng: { type: Number },
        },
        { _id: false }
      ),
    },
  },
  { _id: false }
);

const brandSocialLinkSchema = new mongoose.Schema(
  {
    platform: { type: String, required: true, trim: true },
    url: { type: String, required: true, trim: true },
  },
  { _id: false }
);

const bankDetailsSchema = new mongoose.Schema<BrandBankDetails>(
  {
    bankName: { type: String, trim: true },
    accountName: { type: String, trim: true },
    iban: { type: String, trim: true, uppercase: true },
    fawranNumber: { type: String, trim: true },
    verified: { type: Boolean, default: false },
    updatedAt: { type: Date },
  },
  { _id: false }
);

const commissionHistorySchema = new mongoose.Schema<BrandCommissionHistory>(
  {
    plan: { type: String, required: true },
    rate: { type: Number, required: true },
    effectiveAt: { type: Date, required: true },
    changedBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
  },
  { _id: false }
);

const brandSectionSchema = new mongoose.Schema<BrandSection>(
  {
    title: { type: String, required: true, trim: true },
    description: { type: String, trim: true },
    productIds: {
      type: [mongoose.Schema.Types.ObjectId],
      ref: 'Product',
      default: [],
    },
    displayOrder: { type: Number, default: 0 },
    isActive: { type: Boolean, default: true },
  },
  { timestamps: true }
);

const brandSchema = new mongoose.Schema<Brand>(
  {
    name: {
      type: localizedContentSchema,
      required: true,
    },
    description: {
      type: localizedContentSchema,
    },
    imageUrl: { type: String },
    logoUrl: { type: String },
    coverUrl: { type: String },
    contact: {
      type: brandContactSchema,
    },
    location: {
      type: brandLocationSchema,
    },
    socialLinks: {
      type: [brandSocialLinkSchema],
      default: [],
    },
    onboardingComplete: { type: Boolean, default: true },
    isShowcase: { type: Boolean, default: false, index: true },
    owner: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    members: {
      type: [mongoose.Schema.Types.ObjectId],
      ref: 'User',
    },
    categories: {
      type: [mongoose.Schema.Types.ObjectId],
      ref: 'Category',
      default: [],
    },
    sections: {
      type: [brandSectionSchema],
      default: [],
    },
    commissionPlan: {
      type: String,
      default: DEFAULT_COMMISSION_PLAN,
    },
    commissionRate: {
      type: Number,
      required: true,
      default: DEFAULT_COMMISSION_RATE,
    },
    commissionHistory: { type: [commissionHistorySchema], default: [] },
    bankDetails: { type: bankDetailsSchema },
    couponsEnabled: { type: Boolean, default: true },
  },
  { timestamps: true }
);

export const BrandModel = mongoose.model<Brand>('Brand', brandSchema);
