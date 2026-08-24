import mongoose from 'mongoose';

export const HomeSectionTypes = {
  CURATED_CAMPAIGN: 'curatedCampaign',
  POPULAR_BRANDS: 'popularBrands',
  HOT_PICKS: 'hotPicks',
  LATEST_DROPS: 'latestDrops',
  AVAILABLE_NOW: 'availableNow',
  SHOP_THE_LOOK: 'shopTheLook',
} as const;

export type HomeSectionType =
  (typeof HomeSectionTypes)[keyof typeof HomeSectionTypes];

export const HomeSectionEntityTypes = {
  BRAND: 'brand',
  PRODUCT: 'product',
} as const;

export type HomeSectionEntityType =
  (typeof HomeSectionEntityTypes)[keyof typeof HomeSectionEntityTypes];

export type HomeSectionEntry = {
  id: string;
  section: HomeSectionType;
  entityType: HomeSectionEntityType;
  entityId: mongoose.Types.ObjectId;
  /** Optional admin-selected image. The referenced entity image is the fallback. */
  imageUrl?: string;
  isActive: boolean;
  order: number;
  createdAt: Date;
  updatedAt: Date;
};

const homeSectionSchema = new mongoose.Schema<HomeSectionEntry>(
  {
    section: {
      type: String,
      enum: Object.values(HomeSectionTypes),
      required: true,
    },
    entityType: {
      type: String,
      enum: Object.values(HomeSectionEntityTypes),
      required: true,
    },
    entityId: {
      type: mongoose.Schema.Types.ObjectId,
      required: true,
    },
    imageUrl: { type: String, trim: true },
    isActive: { type: Boolean, default: true },
    order: { type: Number, min: 0, default: 0 },
  },
  { timestamps: true }
);

homeSectionSchema.index({ section: 1, isActive: 1, order: 1 });
homeSectionSchema.index({ section: 1, entityId: 1 }, { unique: true });

export const HomeSectionModel = mongoose.model<HomeSectionEntry>(
  'HomeSection',
  homeSectionSchema
);
