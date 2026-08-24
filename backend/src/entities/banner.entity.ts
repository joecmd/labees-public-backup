import mongoose from 'mongoose';

export const BannerEntityTypes = {
  PRODUCT: 'product',
  BRAND: 'brand',
  CATEGORY: 'category',
} as const;

export type BannerEntityType =
  (typeof BannerEntityTypes)[keyof typeof BannerEntityTypes];

export const BannerSurfaces = {
  MOBILE: 'mobile',
  STOREFRONT: 'storefront',
} as const;

export type BannerSurface =
  (typeof BannerSurfaces)[keyof typeof BannerSurfaces];

export const BannerMediaTypes = {
  IMAGE: 'image',
  VIDEO: 'video',
} as const;

export type BannerMediaType =
  (typeof BannerMediaTypes)[keyof typeof BannerMediaTypes];

export const BannerPlacements = {
  MOBILE_HOME: 'mobileHome',
  HERO: 'hero',
  SALE_BANNER: 'saleBanner',
  STORY_PRIMARY: 'storyPrimary',
  STORY_SECONDARY: 'storySecondary',
  STORY_TERTIARY: 'storyTertiary',
  NEW_ARRIVAL_PRIMARY: 'newArrivalPrimary',
  NEW_ARRIVAL_SECONDARY: 'newArrivalSecondary',
  NEW_ARRIVAL_TERTIARY: 'newArrivalTertiary',
  SHOP_THE_LOOK: 'shopTheLook',
  COLLECTION_WOMEN: 'collectionWomen',
  COLLECTION_WOMEN_TWO: 'collectionWomenTwo',
  COLLECTION_WOMEN_THREE: 'collectionWomenThree',
  COLLECTION_MEN: 'collectionMen',
  COLLECTION_MEN_TWO: 'collectionMenTwo',
  COLLECTION_MEN_THREE: 'collectionMenThree',
  COLLECTION_KIDS: 'collectionKids',
  COLLECTION_KIDS_TWO: 'collectionKidsTwo',
  COLLECTION_KIDS_THREE: 'collectionKidsThree',
  CAMPAIGN_PRIMARY: 'campaignPrimary',
  CAMPAIGN_SECONDARY: 'campaignSecondary',
  DRESS_PRIMARY: 'dressPrimary',
  DRESS_SECONDARY: 'dressSecondary',
  LOOKBOOK_PRIMARY: 'lookbookPrimary',
  LOOKBOOK_SECONDARY: 'lookbookSecondary',
  TESTIMONIAL_ONE: 'testimonialOne',
  TESTIMONIAL_TWO: 'testimonialTwo',
  TESTIMONIAL_THREE: 'testimonialThree',
  JOURNAL_ONE: 'journalOne',
  JOURNAL_TWO: 'journalTwo',
  JOURNAL_THREE: 'journalThree',
  JOURNAL_FOUR: 'journalFour',
} as const;

export type BannerPlacement =
  (typeof BannerPlacements)[keyof typeof BannerPlacements];

export type Banner = {
  id: string;
  imageUrl: string;
  surface: BannerSurface;
  mediaType: BannerMediaType;
  placement: BannerPlacement;
  title?: string;
  subtitle?: string;
  buttonLabel?: string;
  linkUrl?: string;
  // Optional tap target — a banner may be a plain promo image with no
  // destination.
  entityType?: BannerEntityType | null;
  entityId?: mongoose.Types.ObjectId | null;
  isActive: boolean;
  order: number;
  createdAt: Date;
  updatedAt: Date;
};

const bannerSchema = new mongoose.Schema<Banner>(
  {
    imageUrl: { type: String, required: true },
    surface: {
      type: String,
      enum: Object.values(BannerSurfaces),
      default: BannerSurfaces.MOBILE,
      index: true,
    },
    mediaType: {
      type: String,
      enum: Object.values(BannerMediaTypes),
      default: BannerMediaTypes.IMAGE,
    },
    placement: {
      type: String,
      enum: Object.values(BannerPlacements),
      default: BannerPlacements.MOBILE_HOME,
      index: true,
    },
    title: { type: String, trim: true, maxlength: 160 },
    subtitle: { type: String, trim: true, maxlength: 500 },
    buttonLabel: { type: String, trim: true, maxlength: 80 },
    linkUrl: { type: String, trim: true, maxlength: 2048 },
    entityType: {
      type: String,
      enum: Object.values(BannerEntityTypes),
      required: false,
    },
    entityId: {
      type: mongoose.Schema.Types.ObjectId,
      required: false,
      refPath: 'entityType',
    },
    isActive: { type: Boolean, default: true },
    order: { type: Number, default: 0 },
  },
  { timestamps: true }
);

// Index for efficient querying of active banners
bannerSchema.index({ surface: 1, isActive: 1, placement: 1, order: 1 });

export const BannerModel = mongoose.model<Banner>('Banner', bannerSchema);
