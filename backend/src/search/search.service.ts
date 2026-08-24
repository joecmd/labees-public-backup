import { BrandMapper } from '@/brands/brand.mapper';
import { CategoryMapper } from '@/categories/category.mapper';
import { BrandModel } from '@/entities/brand.entity';
import { Category, CategoryModel } from '@/entities/category.entity';
import { ProductModel } from '@/entities/product.entity';
import { ProductMapper } from '@/products/product.mapper';
import { MongoProductDocument } from '@/products/product.types';

export interface SearchResult {
  products: unknown[];
  brands: unknown[];
  categories: unknown[];
  meta: {
    query: string;
    totalResults: number;
    timing: number;
  };
}

export interface SearchOptions {
  limit?: number;
  locale?: string;
  localized?: boolean;
}

class SearchService {
  /**
   * Unified search across Products, Brands, and Categories
   * Uses MongoDB regex for efficient case-insensitive search
   */
  async search(
    query: string,
    options: SearchOptions = {}
  ): Promise<SearchResult> {
    const startTime = Date.now();
    const { limit = 10, locale = 'en', localized = false } = options;

    // Return empty results for empty queries
    if (!query || query.trim().length === 0) {
      return {
        products: [],
        brands: [],
        categories: [],
        meta: { query: '', totalResults: 0, timing: 0 },
      };
    }

    const searchRegex = { $regex: query, $options: 'i' };
    const visibleBrandIds = await BrandModel.find({
      onboardingComplete: { $ne: false },
      isShowcase: { $ne: true },
    }).distinct('_id');

    // Execute parallel queries for performance
    const [products, brands, categories] = await Promise.all([
      // Search products
      ProductModel.find({
        brand: { $in: visibleBrandIds },
        isShowcase: { $ne: true },
        $or: [
          { 'name.en.name': searchRegex },
          { 'name.ar.name': searchRegex },
          { 'description.en.description': searchRegex },
          { 'description.ar.description': searchRegex },
        ],
      })
        .populate('brand', 'name imageUrl')
        .populate('category', 'slug content')
        .limit(limit)
        .lean(),

      // Search brands
      BrandModel.find({
        onboardingComplete: { $ne: false },
        isShowcase: { $ne: true },
        $or: [{ 'name.en.name': searchRegex }, { 'name.ar.name': searchRegex }],
      })
        .limit(limit)
        .lean(),

      // Search categories (only active ones)
      CategoryModel.find({
        isActive: true,
        $or: [
          { 'content.en.name': searchRegex },
          { 'content.ar.name': searchRegex },
          { slug: searchRegex },
        ],
      })
        .limit(limit)
        .lean(),
    ]);

    const timing = Date.now() - startTime;

    return {
      products: products.map(p =>
        ProductMapper.toBriefResponse(
          p as MongoProductDocument,
          locale,
          localized
        )
      ),
      brands: BrandMapper.toBriefResponseArray(brands, locale, localized),
      categories: CategoryMapper.toDetailedResponseArray(
        categories as Category[],
        false,
        locale,
        localized
      ),
      meta: {
        query,
        totalResults: products.length + brands.length + categories.length,
        timing,
      },
    };
  }
}

export const searchService = new SearchService();
