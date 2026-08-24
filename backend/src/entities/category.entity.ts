import mongoose from 'mongoose';

// Localized content structure for category names
export interface LocalizedContent {
  en: {
    name: string;
    description?: string;
  };
  ar: {
    name: string;
    description?: string;
  };
}

export type Category = {
  id: string;
  _id?: mongoose.Types.ObjectId;
  slug: string; // URL-friendly identifier
  content: LocalizedContent; // Localized names and descriptions
  imageUrl?: string | null; // Category image URL
  parent: mongoose.Types.ObjectId | null; // Reference to parent category (null for root categories)
  level: number; // Tree level (0 for root, 1 for child)
  isActive: boolean; // Whether the category is active/visible
  sortOrder: number; // Sort order within the same level
  createdAt: Date;
  updatedAt: Date;
};

// Schema for localized content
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

const categorySchema = new mongoose.Schema<Category>(
  {
    slug: {
      type: String,
      required: true,
      unique: true,
      lowercase: true,
      trim: true,
      match: /^[a-z0-9]+(?:-[a-z0-9]+)*$/, // Only lowercase letters, numbers, and hyphens
    },
    content: {
      type: localizedContentSchema,
      required: true,
    },
    parent: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Category',
      default: null,
    },
    level: {
      type: Number,
      required: true,
      min: 0,
      max: 1, // Maximum 2 levels (0 = root, 1 = child)
    },
    isActive: {
      type: Boolean,
      default: true,
    },
    sortOrder: {
      type: Number,
      default: 0,
    },
    imageUrl: {
      type: String,
      default: null,
    },
  },
  {
    timestamps: true,
  }
);

// Indexes for better performance
categorySchema.index({ slug: 1 }, { unique: true });
categorySchema.index({ parent: 1 });
categorySchema.index({ level: 1 });
categorySchema.index({ isActive: 1 });

// Pre-save middleware to set level based on parent
categorySchema.pre('save', async function (this: Category) {
  if (this.parent) {
    this.level = 1; // Child category
  } else {
    this.level = 0; // Root category
  }
});

export const CategoryModel = mongoose.model<Category>(
  'Category',
  categorySchema
);
