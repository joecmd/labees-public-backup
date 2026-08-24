import { BrandModel } from '@/entities/brand.entity';
import type { LocalizedContent } from '@/entities/category.entity';
import {
  HomeSectionEntityTypes,
  HomeSectionModel,
  HomeSectionTypes,
  type HomeSectionEntityType,
  type HomeSectionType,
} from '@/entities/home-section.entity';
import { ProductModel } from '@/entities/product.entity';
import logger from '@/lib/logger';
import { effectiveProductPrice } from '@/shared/utils/product-pricing';
import { Types } from 'mongoose';
import { canonicalizeMediaUrl } from '@/shared/utils/media-url';
import type {
  CreateHomeSectionEntryRequest,
  HomeSectionAdminListQueryRequest,
  HomeSectionAdminListResponse,
  HomeSectionBrandResponse,
  HomeSectionEntryResponse,
  HomeSectionProductResponse,
  HomeSectionsPublicResponse,
  ReorderHomeSectionEntriesRequest,
  UpdateHomeSectionEntryRequest,
} from './home-section.models';

type PlainHomeSectionEntry = {
  _id: Types.ObjectId;
  section: HomeSectionType;
  entityType: HomeSectionEntityType;
  entityId: Types.ObjectId;
  imageUrl?: string;
  isActive: boolean;
  order: number;
  createdAt: Date;
  updatedAt: Date;
};

type PlainBrand = {
  _id: Types.ObjectId;
  name: LocalizedContent;
  description?: LocalizedContent;
  imageUrl?: string;
  logoUrl?: string;
  coverUrl?: string;
  isShowcase?: boolean;
  onboardingComplete?: boolean;
  createdAt: Date;
  updatedAt: Date;
};

type PlainProduct = {
  _id: Types.ObjectId;
  name: LocalizedContent;
  description?: LocalizedContent;
  originalPrice: number;
  discount?: number;
  discountType?: string;
  deliveryTime?: string;
  deliveryNotes?: string;
  minOrderQty?: number;
  maxOrderQty?: number;
  madeToOrder?: boolean;
  measurementFields?: string[];
  sizeGuideUrl?: string;
  labels?: Array<Types.ObjectId | { _id: Types.ObjectId }>;
  imagePaths: string[];
  variants?: HomeSectionProductResponse['variants'];
  brand: PlainBrand;
  category: {
    _id: Types.ObjectId;
    slug: string;
    content: LocalizedContent;
  };
  createdAt: Date;
  updatedAt: Date;
};

type HydratedTargets = {
  brands: Map<string, HomeSectionBrandResponse>;
  products: Map<string, HomeSectionProductResponse>;
};

type SupportedLocale = 'en' | 'ar';

export class HomeSectionServiceError extends Error {
  constructor(
    message: string,
    readonly statusCode: number
  ) {
    super(message);
    this.name = 'HomeSectionServiceError';
  }
}

export function entityTypeForSection(
  section: HomeSectionType
): HomeSectionEntityType {
  return section === HomeSectionTypes.POPULAR_BRANDS
    ? HomeSectionEntityTypes.BRAND
    : HomeSectionEntityTypes.PRODUCT;
}

class HomeSectionService {
  async getActiveSections(
    locale: SupportedLocale = 'en'
  ): Promise<HomeSectionsPublicResponse> {
    const entries = (await HomeSectionModel.find({ isActive: true })
      .sort({ section: 1, order: 1, createdAt: 1 })
      .lean()) as unknown as PlainHomeSectionEntry[];
    const targets = await this.hydrateTargets(entries, locale);

    const result: HomeSectionsPublicResponse = {
      curatedCampaign: [],
      popularBrands: [],
      hotPicks: [],
      latestDrops: [],
      availableNow: [],
      shopTheLook: [],
    };

    for (const entry of entries) {
      const response = this.toResponse(entry, targets);
      if (!this.hasTarget(response)) continue;
      result[entry.section].push(response);
    }

    return result;
  }

  async getAdminEntries(
    options: HomeSectionAdminListQueryRequest = {},
    locale: SupportedLocale = 'en'
  ): Promise<HomeSectionAdminListResponse> {
    const page = options.page ?? 1;
    const limit = options.limit ?? 20;
    const filter: Record<string, unknown> = {};
    if (options.section !== undefined) filter.section = options.section;
    if (options.isActive !== undefined) filter.isActive = options.isActive;

    const [entries, total] = await Promise.all([
      HomeSectionModel.find(filter)
        .sort({ section: 1, order: 1, createdAt: -1 })
        .skip((page - 1) * limit)
        .limit(limit)
        .lean(),
      HomeSectionModel.countDocuments(filter),
    ]);
    const plainEntries = entries as unknown as PlainHomeSectionEntry[];
    // The admin editor must also be able to identify old showcase entries;
    // public storefront responses still filter showcase data below.
    const targets = await this.hydrateTargets(plainEntries, locale, true);

    return {
      entries: plainEntries.map(entry => this.toResponse(entry, targets)),
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async getEntry(
    entryId: string,
    locale: SupportedLocale = 'en'
  ): Promise<HomeSectionEntryResponse | null> {
    const entry = (await HomeSectionModel.findById(
      entryId
    ).lean()) as unknown as PlainHomeSectionEntry | null;
    if (!entry) return null;
    return this.hydrateOne(entry, locale, true);
  }

  async createEntry(
    data: CreateHomeSectionEntryRequest,
    locale: SupportedLocale = 'en'
  ): Promise<HomeSectionEntryResponse> {
    const entityType = entityTypeForSection(data.section);
    await this.assertTargetExists(entityType, data.entityId);

    const entry = new HomeSectionModel({
      section: data.section,
      entityType,
      entityId: new Types.ObjectId(data.entityId),
      // Popular-brand cards always use the brand's own logo/cover. Custom
      // images are reserved for editorial and product placements.
      imageUrl:
        data.section === HomeSectionTypes.POPULAR_BRANDS
          ? undefined
          : data.imageUrl,
      isActive: data.isActive ?? true,
      order: data.order ?? 0,
    });

    try {
      await entry.save();
    } catch (error: unknown) {
      if (this.isDuplicateKeyError(error)) {
        throw new HomeSectionServiceError(
          'This brand or product is already in the selected home section',
          409
        );
      }
      throw error;
    }

    logger.info(`Home section entry created with ID: ${entry.id}`);
    return this.hydrateOne(
      entry.toObject() as unknown as PlainHomeSectionEntry,
      locale,
      true
    );
  }

  async updateEntry(
    entryId: string,
    data: UpdateHomeSectionEntryRequest,
    locale: SupportedLocale = 'en'
  ): Promise<HomeSectionEntryResponse | null> {
    const existing = (await HomeSectionModel.findById(
      entryId
    ).lean()) as unknown as PlainHomeSectionEntry | null;
    if (!existing) return null;

    const section = data.section ?? existing.section;
    const entityId = data.entityId ?? String(existing.entityId);
    const entityType = entityTypeForSection(section);
    if (data.section !== undefined || data.entityId !== undefined) {
      await this.assertTargetExists(entityType, entityId);
    }

    const updateData: Record<string, unknown> = { entityType };
    if (data.section !== undefined) updateData.section = data.section;
    if (data.entityId !== undefined) {
      updateData.entityId = new Types.ObjectId(data.entityId);
    }
    if (section === HomeSectionTypes.POPULAR_BRANDS) {
      updateData.$unset = { imageUrl: 1 };
    } else if (data.imageUrl !== undefined) {
      updateData.imageUrl = data.imageUrl;
    }
    if (data.isActive !== undefined) updateData.isActive = data.isActive;
    if (data.order !== undefined) updateData.order = data.order;

    let updated: PlainHomeSectionEntry | null;
    try {
      updated = (await HomeSectionModel.findByIdAndUpdate(entryId, updateData, {
        new: true,
        runValidators: true,
      }).lean()) as unknown as PlainHomeSectionEntry | null;
    } catch (error: unknown) {
      if (this.isDuplicateKeyError(error)) {
        throw new HomeSectionServiceError(
          'This brand or product is already in the selected home section',
          409
        );
      }
      throw error;
    }

    if (!updated) return null;
    logger.info(`Home section entry updated with ID: ${entryId}`);
    return this.hydrateOne(updated, locale, true);
  }

  async setEntryActive(
    entryId: string,
    isActive: boolean,
    locale: SupportedLocale = 'en'
  ): Promise<HomeSectionEntryResponse | null> {
    const entry = (await HomeSectionModel.findByIdAndUpdate(
      entryId,
      { isActive },
      { new: true, runValidators: true }
    ).lean()) as unknown as PlainHomeSectionEntry | null;
    if (!entry) return null;
    logger.info(
      `Home section entry ${entryId} ${isActive ? 'enabled' : 'disabled'}`
    );
    return this.hydrateOne(entry, locale, true);
  }

  async reorderEntries(
    data: ReorderHomeSectionEntriesRequest,
    locale: SupportedLocale = 'en'
  ): Promise<HomeSectionEntryResponse[]> {
    const ids = data.items.map(item => item.id);
    const existing = (await HomeSectionModel.find({ _id: { $in: ids } })
      .select('_id')
      .lean()) as unknown as Array<{ _id: Types.ObjectId }>;

    if (existing.length !== ids.length) {
      throw new HomeSectionServiceError(
        'One or more home section entries were not found',
        404
      );
    }

    await HomeSectionModel.bulkWrite(
      data.items.map(item => ({
        updateOne: {
          filter: { _id: new Types.ObjectId(item.id) },
          update: { $set: { order: item.order } },
        },
      }))
    );

    const entries = (await HomeSectionModel.find({ _id: { $in: ids } })
      .sort({ section: 1, order: 1, createdAt: 1 })
      .lean()) as unknown as PlainHomeSectionEntry[];
    const targets = await this.hydrateTargets(entries, locale, true);
    return entries.map(entry => this.toResponse(entry, targets));
  }

  async deleteEntry(entryId: string): Promise<boolean> {
    const deleted = await HomeSectionModel.findByIdAndDelete(entryId);
    if (!deleted) return false;
    logger.info(`Home section entry deleted with ID: ${entryId}`);
    return true;
  }

  private async assertTargetExists(
    entityType: HomeSectionEntityType,
    entityId: string
  ): Promise<void> {
    const exists =
      entityType === HomeSectionEntityTypes.BRAND
        ? await BrandModel.exists({ _id: entityId })
        : await ProductModel.exists({ _id: entityId });

    if (!exists) {
      throw new HomeSectionServiceError(
        `Selected ${entityType} was not found`,
        404
      );
    }
  }

  private async hydrateOne(
    entry: PlainHomeSectionEntry,
    locale: SupportedLocale,
    includeShowcase = false
  ): Promise<HomeSectionEntryResponse> {
    const targets = await this.hydrateTargets(
      [entry],
      locale,
      includeShowcase
    );
    return this.toResponse(entry, targets);
  }

  private async hydrateTargets(
    entries: PlainHomeSectionEntry[],
    locale: SupportedLocale,
    includeShowcase = false
  ): Promise<HydratedTargets> {
    const brandIds = entries
      .filter(entry => entry.entityType === HomeSectionEntityTypes.BRAND)
      .map(entry => entry.entityId);
    const productIds = entries
      .filter(entry => entry.entityType === HomeSectionEntityTypes.PRODUCT)
      .map(entry => entry.entityId);

    const hasGenuineProduct = productIds.length
      ? await ProductModel.exists({ isShowcase: { $ne: true } })
      : null;
    const productFilter: Record<string, unknown> = {
      _id: { $in: productIds },
    };
    if (hasGenuineProduct && !includeShowcase)
      productFilter.isShowcase = { $ne: true };
    const brandFilter: Record<string, unknown> = {
      _id: { $in: brandIds },
    };
    // Home sections are public storefront content. Do not hydrate a stale
    // entry whose brand is still the empty starter record created by an
    // invitation; the admin editor deliberately passes includeShowcase=true
    // so it can still see and repair those entries.
    if (!includeShowcase) {
      brandFilter.onboardingComplete = { $ne: false };
    }
    if (hasGenuineProduct && !includeShowcase)
      brandFilter.isShowcase = { $ne: true };

    const [brandDocuments, productDocuments] = await Promise.all([
      brandIds.length
        ? BrandModel.find(brandFilter)
            .select(
              'name description imageUrl logoUrl coverUrl isShowcase onboardingComplete createdAt updatedAt'
            )
            .lean()
        : Promise.resolve([]),
      productIds.length
        ? ProductModel.find(productFilter)
            .populate(
              'brand',
              'name description imageUrl logoUrl coverUrl onboardingComplete createdAt updatedAt'
            )
            .populate('category', 'slug content')
            .lean()
        : Promise.resolve([]),
    ]);

    const brands = new Map<string, HomeSectionBrandResponse>();
    for (const brand of brandDocuments as unknown as PlainBrand[]) {
      brands.set(String(brand._id), this.mapBrand(brand, locale));
    }

    const products = new Map<string, HomeSectionProductResponse>();
    for (const product of productDocuments as unknown as PlainProduct[]) {
      if (
        !product.brand?._id ||
        product.brand.onboardingComplete === false ||
        !product.category?._id
      )
        continue;
      products.set(String(product._id), this.mapProduct(product, locale));
    }

    return { brands, products };
  }

  private mapBrand(
    brand: PlainBrand,
    locale: SupportedLocale
  ): HomeSectionBrandResponse {
    return {
      id: String(brand._id),
      name: this.localize(brand.name, locale),
      description: brand.description
        ? this.localize(brand.description, locale)
        : undefined,
      imageUrl: canonicalizeMediaUrl(brand.imageUrl),
      logoUrl: canonicalizeMediaUrl(brand.logoUrl),
      coverUrl: canonicalizeMediaUrl(brand.coverUrl),
      createdAt: brand.createdAt,
      updatedAt: brand.updatedAt,
    };
  }

  private mapProduct(
    product: PlainProduct,
    locale: SupportedLocale
  ): HomeSectionProductResponse {
    return {
      id: String(product._id),
      name: this.localize(product.name, locale),
      description: product.description
        ? this.localize(product.description, locale)
        : undefined,
      originalPrice: product.originalPrice,
      discount: product.discount,
      discountType: product.discountType,
      price: effectiveProductPrice(product),
      deliveryTime: product.deliveryTime,
      deliveryNotes: product.deliveryNotes,
      minOrderQty: product.minOrderQty,
      maxOrderQty: product.maxOrderQty,
      madeToOrder: product.madeToOrder,
      measurementFields: product.measurementFields,
      sizeGuideUrl: product.sizeGuideUrl,
      labels: (product.labels ?? []).map(label =>
        String(label instanceof Types.ObjectId ? label : label._id)
      ),
      imagePaths: product.imagePaths,
      imageUrl: canonicalizeMediaUrl(product.imagePaths?.[0]),
      variants: product.variants,
      brand: {
        id: String(product.brand._id),
        name: this.localize(product.brand.name, locale),
        ...(product.brand.description && {
          description: this.localize(product.brand.description, locale),
        }),
        imageUrl: canonicalizeMediaUrl(
          product.brand.logoUrl ??
            product.brand.imageUrl ??
            product.brand.coverUrl
        ),
        logoUrl: product.brand.logoUrl,
      },
      category: {
        id: String(product.category._id),
        slug: product.category.slug,
        content: this.localize(product.category.content, locale),
      },
      createdAt: product.createdAt,
      updatedAt: product.updatedAt,
    };
  }

  private toResponse(
    entry: PlainHomeSectionEntry,
    targets: HydratedTargets
  ): HomeSectionEntryResponse {
    const entityId = String(entry.entityId);
    const brand = targets.brands.get(entityId);
    const product = targets.products.get(entityId);
    const sourceImage =
      entry.entityType === HomeSectionEntityTypes.BRAND
        ? canonicalizeMediaUrl(
            brand?.logoUrl ?? brand?.imageUrl ?? brand?.coverUrl
          )
        : canonicalizeMediaUrl(product?.imageUrl);

    return {
      id: String(entry._id),
      section: entry.section,
      entityType: entry.entityType,
      entityId,
      imageUrl: entry.imageUrl ?? sourceImage ?? null,
      isActive: entry.isActive,
      order: entry.order,
      brand,
      product,
      createdAt: entry.createdAt,
      updatedAt: entry.updatedAt,
    };
  }

  private localize(content: LocalizedContent, locale: SupportedLocale): string {
    return content[locale]?.name ?? content.en?.name ?? 'Untitled';
  }

  private hasTarget(entry: HomeSectionEntryResponse): boolean {
    return entry.entityType === HomeSectionEntityTypes.BRAND
      ? entry.brand !== undefined
      : entry.product !== undefined;
  }

  private isDuplicateKeyError(error: unknown): boolean {
    return (
      typeof error === 'object' &&
      error !== null &&
      'code' in error &&
      (error as { code?: number }).code === 11000
    );
  }
}

export const homeSectionService = new HomeSectionService();
