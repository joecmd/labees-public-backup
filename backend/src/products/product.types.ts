import { Brand } from '@/entities/brand.entity';
import { Category, LocalizedContent } from '@/entities/category.entity';
import { Product } from '@/entities/product.entity';
import { ProductVariant } from '@/shared/constants/product';
import mongoose from 'mongoose';

/**
 * Product with populated category and brand data
 */
export interface PopulatedProduct extends Omit<Product, 'category' | 'brand'> {
  _id: mongoose.Types.ObjectId;
  category: Category;
  brand: Brand;
  variants?: ProductVariant[];
}

/**
 * Product with populated category only
 */
export interface ProductWithCategory extends Omit<Product, 'category'> {
  _id: mongoose.Types.ObjectId;
  category: Category;
  variants?: ProductVariant[];
}

/**
 * Product with populated brand only
 */
export interface ProductWithBrand extends Omit<Product, 'brand'> {
  _id: mongoose.Types.ObjectId;
  brand: Brand;
  variants?: ProductVariant[];
}

/**
 * Raw product document from MongoDB
 */
export interface RawProduct {
  _id: mongoose.Types.ObjectId;
  name: LocalizedContent;
  description?: LocalizedContent;
  originalPrice: number;
  discount?: number;
  discountType?: string;
  stock?: number;
  inventoryTracked?: boolean;
  lowStockThreshold?: number;
  deliveryTime?: string;
  deliveryNotes?: string;
  minOrderQty?: number;
  maxOrderQty?: number;
  madeToOrder?: boolean;
  measurementFields?: string[];
  sizeGuideUrl?: string;
  labels?: mongoose.Types.ObjectId[];
  imagePaths: string[];
  variants?: ProductVariant[];
  brand: mongoose.Types.ObjectId;
  category: mongoose.Types.ObjectId;
  createdAt: Date;
  updatedAt: Date;
}

/**
 * MongoDB Document with populated relations (flexible for various population scenarios)
 */
export interface MongoProductDocument {
  _id: mongoose.Types.ObjectId;
  name: LocalizedContent;
  description?: LocalizedContent;
  originalPrice: number;
  discount?: number;
  discountType?: string;
  stock?: number;
  inventoryTracked?: boolean;
  lowStockThreshold?: number;
  deliveryTime?: string;
  deliveryNotes?: string;
  minOrderQty?: number;
  maxOrderQty?: number;
  madeToOrder?: boolean;
  measurementFields?: string[];
  sizeGuideUrl?: string;
  labels?: mongoose.Types.ObjectId[];
  imagePaths: string[];
  variants?: ProductVariant[];
  category: Category | mongoose.Types.ObjectId;
  brand: Brand | mongoose.Types.ObjectId;
  createdAt: Date;
  updatedAt: Date;
}

/**
 * Category response for product endpoints
 */
export interface ProductCategoryResponse {
  id: string;
  slug: string;
  content: LocalizedContent | string;
}

/**
 * Brand response for product endpoints
 */
export interface ProductBrandResponse {
  id: string;
  name: LocalizedContent | string;
  description?: LocalizedContent | string;
  imageUrl?: string | null;
}

/**
 * Localized category content (flattened)
 */
export type FlattenedCategoryContent = {
  name: string;
  description?: string;
};
