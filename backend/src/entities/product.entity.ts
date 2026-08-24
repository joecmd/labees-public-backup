import mongoose from 'mongoose';
import { LocalizedContent } from './category.entity';
import {
  ProductDeliveryTimes,
  ProductDiscountTypes,
  ProductVariant,
} from '../shared/constants/product';

type ProductDiscountType =
  (typeof ProductDiscountTypes)[keyof typeof ProductDiscountTypes];

type ProductDeliveryTime =
  (typeof ProductDeliveryTimes)[keyof typeof ProductDeliveryTimes];

export type ProductTag = {
  value: string;
  // Where the tag came from: ai (Gemini), vendor (typed), derived (from
  // title/category). Lets us weight/trust tags later for recommendations.
  source: 'ai' | 'vendor' | 'derived';
};

export type AiStatus = 'pending' | 'done' | 'failed';

export type Product = {
  id: string;
  name: LocalizedContent;
  description?: LocalizedContent;
  discountType?: ProductDiscountType;
  originalPrice: number;
  discount?: number;
  // Base inventory is used when the product has no variants. Older products
  // without this flag remain unlimited for backwards compatibility.
  stock?: number;
  inventoryTracked?: boolean;
  // Vendor-defined quantity at or below which the product is considered low
  // stock. A missing value uses the dashboard default of 5.
  lowStockThreshold?: number;
  // Fulfilment metadata surfaced on the product form.
  deliveryTime?: ProductDeliveryTime;
  deliveryNotes?: string;
  // Order-quantity bounds. 0 = no limit (min defaults to 1).
  minOrderQty?: number;
  maxOrderQty?: number;
  // Made-to-order: when true the product is tailored to the customer, and
  // `measurementFields` lists the labels the shopper must fill (e.g. Length,
  // Shoulder, Sleeves for clothing; Wrist, Ring size for jewelry) before
  // adding to cart. Empty/absent when the product is stock (not made-to-order).
  madeToOrder?: boolean;
  measurementFields?: string[];
  sizeGuideUrl?: string;
  // Vendor-managed labels (e.g. "New Collection", "Clearance Sale") used to
  // group products for shoppers. References the vendor's own Label documents.
  labels?: mongoose.Types.ObjectId[];
  brand: mongoose.Types.ObjectId;
  category: mongoose.Types.ObjectId;
  // Temporary launch catalog. Showcase products remain visible only until the
  // first genuine vendor product is published, then public listings hide all
  // showcase items automatically without deleting their records or images.
  isShowcase: boolean;
  createdAt: Date;
  updatedAt: Date;
  imagePaths: string[];
  variants?: ProductVariant[];
  // Internal English tags for analytics/recommendations (mostly hidden from
  // shoppers). Populated async by Gemini after create; back-fillable.
  tags?: ProductTag[];
  // AI-generated DRAFT description (bilingual container). Never auto-published:
  // the vendor pulls it into `description` via the "Generate with AI" button.
  aiDescriptionDraft?: { en?: string; ar?: string };
  // Enrichment lifecycle for the async tag generation.
  aiStatus?: AiStatus;
};

const ProductVariantSchema = new mongoose.Schema<ProductVariant>({
  size: { type: String, trim: true, maxlength: 30 },
  color: { type: String, trim: true },
  colorHex: {
    type: String,
    trim: true,
    match: [/^#([A-Fa-f0-9]{6}|[A-Fa-f0-9]{3})$/, 'Invalid hex color format'],
  },
  price: { type: Number, min: 0, required: true },
  stock: { type: Number, min: 0, default: 0 },
  imagePaths: {
    type: [String],
    required: true,
    validate: (v: string[]) => Array.isArray(v) && v.length > 0,
  },
});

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

const productSchema = new mongoose.Schema<Product>(
  {
    name: {
      type: localizedContentSchema,
      required: true,
    },
    description: {
      type: localizedContentSchema,
    },
    discountType: {
      type: String,
      enum: Object.values(ProductDiscountTypes),
    },
    discount: { type: Number },
    originalPrice: { type: Number, required: true },
    stock: { type: Number, min: 0 },
    inventoryTracked: { type: Boolean, default: false },
    lowStockThreshold: { type: Number, min: 0 },
    deliveryTime: {
      type: String,
      enum: Object.values(ProductDeliveryTimes),
    },
    deliveryNotes: { type: String, trim: true },
    minOrderQty: { type: Number, default: 1, min: 0 },
    maxOrderQty: { type: Number, default: 0, min: 0 },
    madeToOrder: { type: Boolean, default: false },
    measurementFields: { type: [String], default: [] },
    sizeGuideUrl: { type: String, trim: true },
    labels: {
      type: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Label' }],
      default: [],
    },
    brand: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Brand',
      required: true,
    },
    category: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Category',
      required: true,
    },
    isShowcase: { type: Boolean, default: false, index: true },
    imagePaths: { type: [String], required: true },
    variants: { type: [ProductVariantSchema] },
    tags: {
      type: [
        new mongoose.Schema<ProductTag>(
          {
            value: { type: String, required: true, trim: true },
            source: {
              type: String,
              enum: ['ai', 'vendor', 'derived'],
              default: 'ai',
            },
          },
          { _id: false }
        ),
      ],
      default: [],
    },
    aiDescriptionDraft: {
      type: new mongoose.Schema(
        {
          en: { type: String, trim: true },
          ar: { type: String, trim: true },
        },
        { _id: false }
      ),
    },
    aiStatus: {
      type: String,
      enum: ['pending', 'done', 'failed'],
    },
  },
  { timestamps: true }
);

// Tag lookups (future search/recommendations) hit tags.value.
productSchema.index({ 'tags.value': 1 });

// Shopper browse-by-label queries filter on labels.
productSchema.index({ labels: 1 });

export const ProductModel = mongoose.model<Product>('Product', productSchema);
