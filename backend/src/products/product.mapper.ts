import { CategoryMapper } from '@/categories/category.mapper';
import { Brand } from '@/entities/brand.entity';
import { Category, LocalizedContent } from '@/entities/category.entity';
import {
  ProductBriefResponse,
  ProductDetailedResponse,
} from './product.models';
import {
  MongoProductDocument,
  ProductBrandResponse,
  RawProduct,
} from './product.types';
import { effectiveProductPrice } from '@/shared/utils/product-pricing';
import { canonicalizeMediaUrl, canonicalizeMediaUrls } from '@/shared/utils/media-url';

export class ProductMapper {
  private static getStockSummary(
    product: RawProduct | MongoProductDocument
  ): { totalStock?: number; inStock: boolean; lowStock: boolean } {
    const variants = product.variants ?? [];
    const threshold = product.lowStockThreshold ?? 5;
    if (variants.length > 0) {
      const totalStock = variants.reduce(
        (total, variant) => total + (variant.stock ?? 0),
        0
      );
      return {
        totalStock,
        inStock: variants.some(variant => (variant.stock ?? 0) > 0),
        lowStock:
          threshold > 0 &&
          variants.some(
            variant =>
              (variant.stock ?? 0) > 0 && (variant.stock ?? 0) <= threshold
          ),
      };
    }

    // Legacy products without inventory tracking remain orderable and do not
    // pretend to have a finite quantity in the vendor table.
    if (product.inventoryTracked !== true) {
      return { inStock: true, lowStock: false };
    }
    const totalStock = product.stock ?? 0;
    return {
      totalStock,
      inStock: totalStock > 0,
      lowStock: threshold > 0 && totalStock > 0 && totalStock <= threshold,
    };
  }

  /**
   * Get localized content based on language preference
   */
  private static getLocalizedContent(
    content: LocalizedContent | string,
    language: string,
    localized: boolean
  ): LocalizedContent | string {
    // If input is already a string, return as is
    if (typeof content === 'string') {
      return content;
    }

    if (!localized) {
      return content; // Return full localized object
    }

    // Return localized string based on language
    const lang = language === 'ar' ? 'ar' : 'en';
    return content[lang]?.name || content.en?.name || 'Untitled';
  }

  /**
   * Older seed data stored a generic heading ("Premium Quality") in `name`
   * and the useful copy in `description`. Prefer the useful copy when present,
   * while keeping dashboard-created descriptions (stored in `name`) working.
   */
  private static getLocalizedDescription(
    content: LocalizedContent | string,
    language: string,
    localized: boolean
  ): LocalizedContent | string {
    if (typeof content === 'string' || !localized) return content;
    const lang = language === 'ar' ? 'ar' : 'en';
    return (
      content[lang]?.description ||
      content[lang]?.name ||
      content.en?.description ||
      content.en?.name ||
      ''
    );
  }
  /**
   * Transform product entity to brief response (for lists)
   * Minimal data for product listings
   */
  static toBriefResponse(
    product: RawProduct | MongoProductDocument,
    locale: string = 'en',
    localized: boolean = false
  ): ProductBriefResponse {
    const stockSummary = this.getStockSummary(product);
    return {
      id: product._id.toString(),
      name: this.getLocalizedContent(product.name, locale, localized),
      originalPrice: product.originalPrice,
      discount: product.discount,
      discountType: product.discountType,
      stock: product.stock,
      inventoryTracked: product.inventoryTracked,
      lowStockThreshold: product.lowStockThreshold,
      ...stockSummary,
      deliveryTime: product.deliveryTime,
      deliveryNotes: product.deliveryNotes,
      minOrderQty: product.minOrderQty,
      maxOrderQty: product.maxOrderQty,
      madeToOrder: product.madeToOrder,
      measurementFields: product.measurementFields,
      sizeGuideUrl: product.sizeGuideUrl || undefined,
      labels: this.mapLabelIds(product.labels),
      imagePaths: canonicalizeMediaUrls(product.imagePaths),
      price: this.calculateFinalPrice(product),
      imageUrl: canonicalizeMediaUrl(product.imagePaths?.[0]),
      createdAt: product.createdAt,
      updatedAt: product.updatedAt,
    };
  }

  /** Normalize a product's `labels` (raw or populated) to a list of id strings. */
  private static mapLabelIds(
    labels: RawProduct['labels'] | MongoProductDocument['labels']
  ): string[] {
    if (!labels) return [];
    return labels.map(label => {
      if (label && typeof label === 'object' && '_id' in label) {
        return String((label as { _id: unknown })._id);
      }
      return String(label);
    });
  }

  /**
   * Transform product entity to detailed response (for single product views)
   * Includes full product information with populated category and brand
   */
  static toDetailedResponse(
    product: MongoProductDocument,
    locale: string = 'en',
    localized = false
  ): ProductDetailedResponse {
    if (!this.isProductPopulated(product)) {
      throw new Error(
        'Category and brand must be populated for detailed response'
      );
    }

    const stockSummary = this.getStockSummary(product);
    return {
      id: product._id.toString(),
      name: this.getLocalizedContent(product.name, locale, localized),
      description: product.description
        ? this.getLocalizedDescription(product.description, locale, localized)
        : undefined,
      originalPrice: product.originalPrice,
      discount: product.discount,
      discountType: product.discountType,
      stock: product.stock,
      inventoryTracked: product.inventoryTracked,
      lowStockThreshold: product.lowStockThreshold,
      ...stockSummary,
      deliveryTime: product.deliveryTime,
      deliveryNotes: product.deliveryNotes,
      minOrderQty: product.minOrderQty,
      maxOrderQty: product.maxOrderQty,
      madeToOrder: product.madeToOrder,
      measurementFields: product.measurementFields,
      sizeGuideUrl: product.sizeGuideUrl || undefined,
      labels: this.mapLabelIds(product.labels),
      imagePaths: canonicalizeMediaUrls(product.imagePaths),
      price: this.calculateFinalPrice(product),
      imageUrl: canonicalizeMediaUrl(product.imagePaths?.[0]),
      variants: product.variants,
      category: CategoryMapper.toProductCategoryResponse(
        product.category as Category,
        locale,
        localized
      ),
      brand: this.transformBrandData(product.brand as Brand, locale, localized),
      createdAt: product.createdAt,
      updatedAt: product.updatedAt,
    };
  }

  /**
   * Transform brand data for product responses
   */
  private static transformBrandData(
    brand: Brand & {
      _id?: { toString(): string };
      id?: { toString(): string };
    },
    locale: string = 'en',
    localized: boolean = false
  ): ProductBrandResponse {
    return {
      id: brand._id?.toString() || brand.id?.toString(),
      name: this.getLocalizedContent(brand.name, locale, localized),
      description: brand.description
        ? this.getLocalizedContent(brand.description, locale, localized)
        : undefined,
      // Include the brand image so the mobile product → brand navigation can
      // show the brand logo/banner (was previously omitted → broken image).
      imageUrl:
        canonicalizeMediaUrl(
          brand.logoUrl ?? brand.imageUrl ?? brand.coverUrl
        ) ?? null,
    };
  }

  /**
   * Transform array of products to brief responses
   */
  static toBriefResponseArray(
    products: RawProduct[] | MongoProductDocument[],
    locale: string = 'en',
    localized: boolean = false
  ): ProductBriefResponse[] {
    return products.map(product =>
      this.toBriefResponse(product, locale, localized)
    );
  }

  /**
   * Transform array of products to detailed responses
   */
  static toDetailedResponseArray(
    products: MongoProductDocument[],
    locale: string = 'en',
    localized = false
  ): ProductDetailedResponse[] {
    return products.map(product =>
      this.toDetailedResponse(product, locale, localized)
    );
  }

  /**
   * Transform product for use in brand responses (brief format with category)
   */
  static toBrandProductResponse(
    product: MongoProductDocument,
    locale: string = 'en',
    localized = false
  ): ProductDetailedResponse {
    return this.toDetailedResponse(product, locale, localized);
  }

  /**
   * Calculate final price considering discount
   */
  static calculateFinalPrice(
    product: RawProduct | MongoProductDocument
  ): number {
    return effectiveProductPrice(product);
  }

  /**
   * Transform product with calculated final price
   */
  static toResponseWithFinalPrice(
    product: RawProduct | MongoProductDocument,
    detailed = false,
    locale: string = 'en',
    localized = false
  ): (ProductBriefResponse | ProductDetailedResponse) & { finalPrice: number } {
    if (detailed && this.isProductPopulated(product)) {
      const baseResponse = this.toDetailedResponse(product, locale, localized);
      return {
        ...baseResponse,
        finalPrice: this.calculateFinalPrice(product),
      };
    } else {
      const baseResponse = this.toBriefResponse(product);
      return {
        ...baseResponse,
        finalPrice: this.calculateFinalPrice(product),
      };
    }
  }

  /**
   * Type guard to check if product has populated category and brand
   */
  private static isProductPopulated(
    product: MongoProductDocument
  ): product is MongoProductDocument & { category: Category; brand: Brand } {
    return (
      typeof product.category === 'object' &&
      'slug' in product.category &&
      typeof product.brand === 'object' &&
      'name' in product.brand
    );
  }
}
