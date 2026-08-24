import mongoose from 'mongoose';

export const FashionInteractionTypes = [
  'impression',
  'product_view',
  'image_swipe',
  'search',
  'category_view',
  'brand_view',
  'color_select',
  'size_select',
  'favorite',
  'unfavorite',
  'add_to_cart',
  'remove_from_cart',
  'checkout_started',
  'purchase',
] as const;

export type FashionInteractionType = (typeof FashionInteractionTypes)[number];

export type FashionInteraction = {
  user: mongoose.Types.ObjectId;
  eventType: FashionInteractionType;
  engagementWeight: number;
  product?: mongoose.Types.ObjectId;
  brand?: mongoose.Types.ObjectId;
  category?: mongoose.Types.ObjectId;
  order?: mongoose.Types.ObjectId;
  tags: string[];
  selectedColor?: string;
  selectedSize?: string;
  query?: string;
  sourceSurface?: string;
  locale?: string;
  sessionId?: string;
  resultPosition?: number;
  dwellTimeMs?: number;
  occurredAt: Date;
  expiresAt: Date;
  createdAt: Date;
  updatedAt: Date;
};

const fashionInteractionSchema = new mongoose.Schema<FashionInteraction>(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    eventType: {
      type: String,
      enum: FashionInteractionTypes,
      required: true,
      index: true,
    },
    engagementWeight: { type: Number, required: true },
    product: { type: mongoose.Schema.Types.ObjectId, ref: 'Product' },
    brand: { type: mongoose.Schema.Types.ObjectId, ref: 'Brand' },
    category: { type: mongoose.Schema.Types.ObjectId, ref: 'Category' },
    order: { type: mongoose.Schema.Types.ObjectId, ref: 'Order' },
    tags: { type: [String], default: [] },
    selectedColor: { type: String, trim: true, maxlength: 80 },
    selectedSize: { type: String, trim: true, maxlength: 80 },
    query: { type: String, trim: true, maxlength: 200 },
    sourceSurface: { type: String, trim: true, maxlength: 80 },
    locale: { type: String, trim: true, maxlength: 16 },
    sessionId: { type: String, trim: true, maxlength: 100 },
    resultPosition: { type: Number, min: 0, max: 10000 },
    dwellTimeMs: { type: Number, min: 0, max: 86400000 },
    occurredAt: { type: Date, required: true },
    expiresAt: { type: Date, required: true },
  },
  { timestamps: true }
);

fashionInteractionSchema.index({ user: 1, occurredAt: -1 });
fashionInteractionSchema.index({ user: 1, eventType: 1, occurredAt: -1 });
fashionInteractionSchema.index({ expiresAt: 1 }, { expireAfterSeconds: 0 });

export const FashionInteractionModel = mongoose.model<FashionInteraction>(
  'FashionInteraction',
  fashionInteractionSchema
);
