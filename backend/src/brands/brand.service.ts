import { BrandModel, BrandSection } from '@/entities/brand.entity';
import { CategoryModel } from '@/entities/category.entity';
import { IssueModel } from '@/entities/issue.entity';
import { OrderModel } from '@/entities/order.entity';
import { ProductReviewModel } from '@/entities/product-review.entity';
import { ProductModel } from '@/entities/product.entity';
import { UserModel } from '@/entities/user.entity';
import {
  CommissionPlanType,
  CommissionRateByPlan,
} from '@/shared/constants/commission';
import { ProductReviewMapper } from '@/product-reviews/product-review.mapper';
import { ProductMapper } from '@/products/product.mapper';
import { MongoProductDocument } from '@/products/product.types';
import { UserGender, UserRoles } from '@/shared/constants/user';
import ApiError from '@/shared/errors/api-error';
import { Types } from 'mongoose';
import { IBrandMemberService, IBrandService } from './brand.interfaces';
import { BrandMapper } from './brand.mapper';
import {
  BrandIssuesQueryRequest,
  BrandIssuesResponse,
  BrandListResponse,
  BrandMemberListResponse,
  BrandMemberResponse,
  BrandProductsRequestOptions,
  BrandProductsResponse,
  BrandPayoutDetailsResponse,
  BrandResponse,
  BrandWithCategoriesResponse,
  CreateBrandMemberRequest,
  CreateBrandMemberResponse,
  CreateBrandRequest,
  CreateBrandResponse,
  CreateSectionRequest,
  SectionResponse,
  UpdateBrandMemberRequest,
  UpdateBrandRequest,
  UpdateBrandPayoutDetailsRequest,
  UpdateSectionRequest,
} from './brand.models';

class BrandService implements IBrandService {
  private async validateMainCategories(
    categoryIds: string[]
  ): Promise<Types.ObjectId[]> {
    if (!categoryIds || categoryIds.length === 0) return [];

    const objectIds = categoryIds.map(id => new Types.ObjectId(id));
    const categories = await CategoryModel.find({ _id: { $in: objectIds } })
      .select('level')
      .lean();

    if (categories.length !== categoryIds.length) {
      throw new ApiError('One or more categories not found', 404);
    }

    const invalidCategories = categories.filter(c => c.level !== 0);
    if (invalidCategories.length > 0) {
      throw new ApiError(
        'Only main categories (level: 0) can be assigned to a brand',
        400
      );
    }

    return objectIds;
  }

  async createBrand(
    ownerId: string,
    data: CreateBrandRequest
  ): Promise<CreateBrandResponse> {
    try {
      // Check if brand owner already has a brand
      const existingBrand = await BrandModel.findOne({
        owner: new Types.ObjectId(ownerId),
      });

      if (existingBrand) {
        throw new ApiError('Brand owner can only create one brand', 409);
      }

      // Check if brand name already exists
      const existingBrandName = await BrandModel.findOne({ name: data.name });
      if (existingBrandName) {
        throw new ApiError('Brand name already exists', 409);
      }

      let validCategories: Types.ObjectId[] = [];
      if (data.categoryIds) {
        validCategories = await this.validateMainCategories(data.categoryIds);
      }

      const brand = new BrandModel({
        ...data,
        categories: validCategories,
        owner: new Types.ObjectId(ownerId),
        // Resolve the chosen plan tier to its fractional rate, stored on the
        // brand and later snapshotted onto each order at creation.
        commissionPlan: data.commissionPlan,
        commissionRate:
          CommissionRateByPlan[data.commissionPlan as CommissionPlanType],
      });

      const savedBrand = await brand.save();

      return {
        brand: BrandMapper.toBriefResponse(savedBrand),
      };
    } catch (error) {
      if (error instanceof ApiError) {
        throw error;
      }
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to create brand: ${errorMessage}`, 500);
    }
  }

  async updateBrand(
    brandId: string,
    ownerId: string,
    data: UpdateBrandRequest,
    adminOverride: boolean = false
  ): Promise<BrandResponse> {
    try {
      // Check if brand name already exists (excluding current brand)
      if (data.name) {
        const existingBrand = await BrandModel.findOne({
          name: data.name,
          _id: { $ne: new Types.ObjectId(brandId) },
        });
        if (existingBrand) {
          throw new ApiError('Brand name already exists', 409);
        }
      }

      const brand = await BrandModel.findOne({
        _id: new Types.ObjectId(brandId),
        ...(adminOverride ? {} : { owner: new Types.ObjectId(ownerId) }),
      });

      if (!brand) {
        throw new ApiError('Brand not found or not owned by user', 404);
      }

      // Check category restrictions if categoryIds is being updated
      if (data.categoryIds) {
        const newCategoryIds = await this.validateMainCategories(
          data.categoryIds
        );

        // Find which categories are being removed
        const currentCategoryIds = brand.categories || [];
        const removedCategoryIds = currentCategoryIds.filter(
          id => !newCategoryIds.some(newId => newId.equals(id))
        );

        if (removedCategoryIds.length > 0) {
          // Check if any products exist for the removed categories or their children
          const childCategories = await CategoryModel.find({
            parent: { $in: removedCategoryIds },
          }).distinct('_id');
          const allRemovedIds = [...removedCategoryIds, ...childCategories];

          const productCount = await ProductModel.countDocuments({
            brand: brand._id,
            category: { $in: allRemovedIds },
          });

          if (productCount > 0) {
            throw new ApiError(
              'Cannot remove categories that are currently used by products',
              422
            );
          }
        }

        (data as any).categories = newCategoryIds;
      }

      const updatePayload = { ...data };
      delete updatePayload.categoryIds;

      const updatedBrand = await BrandModel.findByIdAndUpdate(
        brandId,
        updatePayload,
        { new: true, runValidators: true }
      );

      if (!updatedBrand) {
        throw new ApiError('Brand not found or not owned by user', 404);
      }

      return BrandMapper.toBriefResponse(updatedBrand);
    } catch (error) {
      if (error instanceof ApiError) {
        throw error;
      }
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to update brand: ${errorMessage}`, 500);
    }
  }

  async getPayoutDetails(
    ownerId: string
  ): Promise<BrandPayoutDetailsResponse | null> {
    const brand = await BrandModel.findOne({
      owner: new Types.ObjectId(ownerId),
    })
      .select({ bankDetails: 1 })
      .lean();
    if (!brand) throw new ApiError('Brand not found', 404);
    return brand.bankDetails ?? null;
  }

  async updatePayoutDetails(
    ownerId: string,
    input: UpdateBrandPayoutDetailsRequest
  ): Promise<BrandPayoutDetailsResponse> {
    const brand = await BrandModel.findOneAndUpdate(
      { owner: new Types.ObjectId(ownerId) },
      {
        bankDetails: {
          bankName: input.bankName,
          accountName: input.accountName,
          iban: input.iban || undefined,
          fawranNumber: input.fawranNumber || undefined,
          verified: false,
          updatedAt: new Date(),
        },
      },
      { new: true, runValidators: true }
    );
    if (!brand) throw new ApiError('Brand not found', 404);
    return brand.bankDetails!;
  }

  async getBrandById(
    brandId: string,
    locale: string = 'en',
    localized: boolean = false
  ): Promise<BrandResponse | null> {
    try {
      const brand = await BrandModel.findById(brandId);
      const hasGenuineCatalogProduct = await ProductModel.exists({
        isShowcase: { $ne: true },
      });
      return brand &&
        brand.onboardingComplete !== false &&
        !(hasGenuineCatalogProduct && brand.isShowcase)
        ? BrandMapper.toBriefResponse(brand, locale, localized)
        : null;
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to get brand: ${errorMessage}`, 500);
    }
  }

  async getBrandByOwnerId(
    ownerId: string,
    locale: string = 'en',
    localized: boolean = false,
    ownerEmail?: string
  ): Promise<BrandResponse | null> {
    try {
      let brand = await BrandModel.findOne({
        owner: new Types.ObjectId(ownerId),
      }).sort({ isShowcase: 1, createdAt: 1 });
      // Compatibility fallback for a legacy/invited record whose owner value
      // was serialized differently. Email only locates the candidate; strict
      // owner-id equality is still required, so this cannot claim another
      // vendor's store.
      if (!brand && ownerEmail) {
        const candidate = await BrandModel.findOne({
          'contact.email': ownerEmail.toLowerCase(),
        });
        if (candidate && String(candidate.owner) === ownerId) {
          brand = candidate;
        }
      }
      return brand
        ? BrandMapper.toBriefResponse(brand, locale, localized)
        : null;
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to get brand by owner: ${errorMessage}`, 500);
    }
  }

  async getAllBrands(
    page: number = 1,
    limit: number = 10,
    locale: string = 'en',
    localized: boolean = false,
    categoryId?: string,
    categoryIds?: string[],
    search?: string
  ): Promise<BrandListResponse> {
    try {
      const skip = (page - 1) * limit;

      // Build filter
      // Public catalog pages must never expose the empty starter brand that is
      // created when a vendor invitation is claimed. Admin screens still use
      // their own queries and can continue to manage those incomplete brands.
      const filter: Record<string, unknown> = {
        onboardingComplete: { $ne: false },
      };
      const hasGenuineProduct = await ProductModel.exists({
        isShowcase: { $ne: true },
      });
      if (hasGenuineProduct) filter.isShowcase = { $ne: true };

      // Normalize category filter: prefer categoryIds, fallback to categoryId
      const targetCategoryIds = categoryIds?.length
        ? categoryIds
        : categoryId
          ? [categoryId]
          : [];

      // Category filter: find brands that have products in ANY of the specified categories
      if (targetCategoryIds.length > 0) {
        const categoryObjectIds = targetCategoryIds.map(
          id => new Types.ObjectId(id)
        );
        const productFilter: Record<string, unknown> = {
          category: { $in: categoryObjectIds },
        };
        if (hasGenuineProduct) productFilter.isShowcase = { $ne: true };
        const brandsWithProducts = await ProductModel.distinct(
          'brand',
          productFilter
        );
        filter._id = { $in: brandsWithProducts };
      }

      // Search filter: case-insensitive search on name
      if (search) {
        filter.$or = [
          { 'name.en.name': { $regex: search, $options: 'i' } },
          { 'name.ar.name': { $regex: search, $options: 'i' } },
        ];
      }

      const [brands, total] = await Promise.all([
        BrandModel.find(filter).sort({ createdAt: -1 }).skip(skip).limit(limit),
        BrandModel.countDocuments(filter),
      ]);

      const totalPages = Math.ceil(total / limit);

      return {
        brands: BrandMapper.toBriefResponseArray(brands, locale, localized),
        pagination: {
          page,
          limit,
          total,
          totalPages,
        },
      };
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to get brands: ${errorMessage}`, 500);
    }
  }

  async deleteBrand(brandId: string, ownerId: string): Promise<boolean> {
    try {
      const result = await BrandModel.findOneAndDelete({
        _id: new Types.ObjectId(brandId),
        owner: new Types.ObjectId(ownerId),
      });
      return !!result;
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to delete brand: ${errorMessage}`, 500);
    }
  }

  async getBrandWithCategories(
    brandId: string,
    localized = false,
    _locale: string = 'en'
  ): Promise<BrandWithCategoriesResponse | null> {
    try {
      const brand = await BrandModel.findById(brandId)
        .populate('owner')
        .populate('categories');

      const hasGenuineCatalogProduct = await ProductModel.exists({
        isShowcase: { $ne: true },
      });
      if (
        !brand ||
        brand.onboardingComplete === false ||
        (hasGenuineCatalogProduct && brand.isShowcase)
      ) {
        return null;
      }

      // Format explicitly assigned categories and calculate product counts
      const categoriesPromises = (brand.categories || []).map(
        async (cat: any) => {
          // Find child categories
          const childCategoryIds = await CategoryModel.find({
            parent: cat._id,
          }).distinct('_id');
          const allIds = [cat._id, ...childCategoryIds];

          // Count products for this brand in this category or its children
          const productCount = await ProductModel.countDocuments({
            brand: brand._id,
            category: { $in: allIds },
          });

          // Transform category content based on localized parameter and locale
          const transformedContent = localized
            ? (_locale === 'ar'
                ? cat.content.ar?.name || cat.content.en?.name
                : cat.content.en?.name || cat.content.ar?.name) ||
              'Unknown Category'
            : cat.content;

          return {
            id: cat._id.toString(),
            slug: cat.slug,
            content: transformedContent,
            productCount,
          };
        }
      );

      const categories = await Promise.all(categoriesPromises);

      // Sort categories alphabetically
      categories.sort((a, b) => {
        const nameA = localized
          ? (a.content as string)
          : (a.content as any).en?.name || '';
        const nameB = localized
          ? (b.content as string)
          : (b.content as any).en?.name || '';
        return nameA.localeCompare(nameB);
      });

      return {
        brand: BrandMapper.toDetailedResponse(brand, _locale, localized),
        categories,
      };
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(
        `Failed to get brand with categories: ${errorMessage}`,
        500
      );
    }
  }

  async addCategoryToBrand(
    brandId: string,
    categoryId: string
  ): Promise<BrandWithCategoriesResponse> {
    try {
      const brand = await BrandModel.findById(brandId);
      if (!brand) throw new ApiError('Brand not found', 404);

      const category = await CategoryModel.findById(categoryId);
      if (!category) throw new ApiError('Category not found', 404);

      if (category.level !== 0) {
        throw new ApiError(
          'Only main categories (level: 0) can be assigned to a brand',
          400
        );
      }

      const catObjectId = new Types.ObjectId(categoryId);

      if (!brand.categories.some(id => id.equals(catObjectId))) {
        brand.categories.push(catObjectId);
        await brand.save();
      }

      const updated = await this.getBrandWithCategories(brandId);
      if (!updated) throw new ApiError('Failed to fetch updated brand', 500);
      return updated;
    } catch (error) {
      if (error instanceof ApiError) throw error;
      throw new ApiError(`Failed to add category to brand: ${error}`, 500);
    }
  }

  async removeCategoryFromBrand(
    brandId: string,
    categoryId: string
  ): Promise<BrandWithCategoriesResponse> {
    try {
      const brand = await BrandModel.findById(brandId);
      if (!brand) throw new ApiError('Brand not found', 404);

      const catObjectId = new Types.ObjectId(categoryId);
      const categoryIndex = brand.categories.findIndex(id =>
        id.equals(catObjectId)
      );

      if (categoryIndex === -1) {
        throw new ApiError('Category is not assigned to this brand', 404);
      }

      // Check if products exist for this main category or its children
      const childCategoryIds = await CategoryModel.find({
        parent: catObjectId,
      }).distinct('_id');
      const allIds = [catObjectId, ...childCategoryIds];

      const productCount = await ProductModel.countDocuments({
        brand: brand._id,
        category: { $in: allIds },
      });

      if (productCount > 0) {
        throw new ApiError(
          'Cannot remove category: brand has products in this category',
          422
        );
      }

      brand.categories.splice(categoryIndex, 1);
      await brand.save();

      const updated = await this.getBrandWithCategories(brandId);
      if (!updated) throw new ApiError('Failed to fetch updated brand', 500);
      return updated;
    } catch (error) {
      if (error instanceof ApiError) throw error;
      throw new ApiError(`Failed to remove category from brand: ${error}`, 500);
    }
  }

  async getBrandProducts(
    brandId: string,
    options: BrandProductsRequestOptions = {}
  ): Promise<BrandProductsResponse> {
    try {
      const {
        categoryId,
        categorySlug,
        page = 1,
        limit = 10,
        localized = false,
        locale = 'en',
        search,
        includeUnpublished = false,
      } = options;
      const skip = (page - 1) * limit;

      const brand = await BrandModel.findById(brandId)
        .select('onboardingComplete isShowcase')
        .lean();
      const hasGenuineCatalogProduct = await ProductModel.exists({
        isShowcase: { $ne: true },
      });
      if (
        !brand ||
        (!includeUnpublished && brand.onboardingComplete === false) ||
        (!includeUnpublished && hasGenuineCatalogProduct && brand.isShowcase)
      ) {
        throw new ApiError('Brand not found', 404);
      }

      // Build query
      const query: Record<string, unknown> = {
        brand: new Types.ObjectId(brandId),
      };

      // Add category filter if provided. Match the category AND its
      // descendant subcategories, so a ROOT category (e.g. "Fine Jewelry")
      // returns products tagged to its children (e.g. "Fine-Necklaces").
      let filterCategoryId: Types.ObjectId | null = null;
      if (categoryId) {
        filterCategoryId = new Types.ObjectId(categoryId);
      } else if (categorySlug) {
        const category = await CategoryModel.findOne({ slug: categorySlug });
        if (category) {
          filterCategoryId = category._id as Types.ObjectId;
        } else {
          throw new ApiError('Category not found', 404);
        }
      }
      if (filterCategoryId) {
        const childIds = await CategoryModel.find({
          parent: filterCategoryId,
        }).distinct('_id');
        query.category = { $in: [filterCategoryId, ...childIds] };
      }

      // Add search filter on product name (en/ar)
      if (search) {
        const regex = { $regex: search, $options: 'i' };
        query.$or = [{ 'name.en.name': regex }, { 'name.ar.name': regex }];
      }

      if (hasGenuineCatalogProduct && !includeUnpublished) {
        query.isShowcase = { $ne: true };
      }

      const [products, total] = await Promise.all([
        ProductModel.find(query)
          .populate({
            path: 'category',
            select: 'slug content',
          })
          .populate({
            path: 'brand',
            select: 'name description imageUrl',
          })
          .sort({ createdAt: -1 })
          .skip(skip)
          .limit(limit),
        ProductModel.countDocuments(query),
      ]);

      const totalPages = Math.ceil(total / limit);

      const formattedProducts = products.map(product =>
        ProductMapper.toBrandProductResponse(
          product as MongoProductDocument,
          locale,
          localized
        )
      );

      return {
        products: formattedProducts,
        pagination: {
          page,
          limit,
          total,
          totalPages,
        },
      };
    } catch (error) {
      if (error instanceof ApiError) {
        throw error;
      }
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to get brand products: ${errorMessage}`, 500);
    }
  }

  async getBrandReviews(
    brandId: string,
    options: {
      page?: number;
      limit?: number;
      productId?: string;
      rating?: number;
      search?: string;
    } = {}
  ) {
    try {
      const { page = 1, limit = 10, productId, rating, search } = options;
      const skip = (page - 1) * limit;

      // Verify brand exists
      const brand = await BrandModel.findById(brandId)
        .select({ _id: 1 })
        .lean();
      if (!brand) {
        throw new ApiError('Brand not found', 404);
      }

      // Get all product IDs for this brand (or restrict to one product)
      let productIds: Types.ObjectId[];
      if (productId) {
        productIds = [new Types.ObjectId(productId)];
      } else {
        const products = await ProductModel.find({
          brand: new Types.ObjectId(brandId),
        })
          .select({ _id: 1 })
          .lean<Array<{ _id: Types.ObjectId }>>();
        productIds = products.map(p => p._id);
      }

      if (productIds.length === 0) {
        return {
          summary: {
            averageRating: 0,
            totalReviews: 0,
            ratingDistribution: { 1: 0, 2: 0, 3: 0, 4: 0, 5: 0 },
          },
          reviews: [],
          pagination: {
            currentPage: page,
            totalPages: 0,
            totalItems: 0,
            limit,
          },
        };
      }

      type RatingFilter = {
        product: { $in: Types.ObjectId[] };
        rating?: number;
      };
      const matchFilter: RatingFilter = { product: { $in: productIds } };
      if (rating) matchFilter.rating = rating;

      type PopulatedBrandReview = {
        _id: { toString(): string };
        user: { _id: { toString(): string }; fullName: string } | null;
        product: {
          _id: { toString(): string };
          name?: { en?: { name?: string }; ar?: { name?: string } };
        } | null;
        rating: number;
        title: string;
        comment: string;
        createdAt: Date;
        updatedAt: Date;
      };

      type DistAgg = {
        _id: null;
        averageRating: number;
        totalReviews: number;
        dist1: number;
        dist2: number;
        dist3: number;
        dist4: number;
        dist5: number;
      };

      // Build the query for reviews, applying search on user fullName or comment
      const reviewQuery = ProductReviewModel.find(matchFilter)
        .sort({ createdAt: -1 })
        .populate({ path: 'user', select: 'fullName' })
        .populate({ path: 'product', select: 'name' });

      // For search, we fetch with populate then filter in memory (since user is a ref)
      // If no search, we can use skip/limit directly on DB query
      let reviews: PopulatedBrandReview[];
      let totalItems: number;

      if (search) {
        const searchRegex = new RegExp(search, 'i');
        const allReviews = await reviewQuery.lean<PopulatedBrandReview[]>();
        const filtered = allReviews.filter(
          r =>
            (r.user && searchRegex.test(r.user.fullName)) ||
            searchRegex.test(r.comment || '') ||
            searchRegex.test(r.title || '')
        );
        totalItems = filtered.length;
        reviews = filtered.slice(skip, skip + limit);
      } else {
        [reviews, totalItems] = await Promise.all([
          reviewQuery.skip(skip).limit(limit).lean<PopulatedBrandReview[]>(),
          ProductReviewModel.countDocuments(matchFilter),
        ]);
      }

      const aggregatedSummary = await ProductReviewModel.aggregate<DistAgg>([
        { $match: matchFilter },
        {
          $group: {
            _id: null,
            averageRating: { $avg: '$rating' },
            totalReviews: { $sum: 1 },
            dist1: { $sum: { $cond: [{ $eq: ['$rating', 1] }, 1, 0] } },
            dist2: { $sum: { $cond: [{ $eq: ['$rating', 2] }, 1, 0] } },
            dist3: { $sum: { $cond: [{ $eq: ['$rating', 3] }, 1, 0] } },
            dist4: { $sum: { $cond: [{ $eq: ['$rating', 4] }, 1, 0] } },
            dist5: { $sum: { $cond: [{ $eq: ['$rating', 5] }, 1, 0] } },
          },
        },
      ]);

      const summaryRow = aggregatedSummary[0];
      const ratingDistribution = {
        1: summaryRow?.dist1 ?? 0,
        2: summaryRow?.dist2 ?? 0,
        3: summaryRow?.dist3 ?? 0,
        4: summaryRow?.dist4 ?? 0,
        5: summaryRow?.dist5 ?? 0,
      } as Record<1 | 2 | 3 | 4 | 5, number>;

      return {
        summary: ProductReviewMapper.toSummary(
          summaryRow?.averageRating ?? 0,
          summaryRow?.totalReviews ?? 0,
          ratingDistribution
        ),
        reviews: reviews.map(r => ({
          ...ProductReviewMapper.toReviewResponse(r),
          product: r.product
            ? {
                id: r.product._id.toString(),
                name:
                  r.product.name?.en?.name || r.product.name?.ar?.name || '',
              }
            : null,
        })),
        pagination: ProductReviewMapper.toPagination(page, limit, totalItems),
      };
    } catch (error) {
      if (error instanceof ApiError) throw error;
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to get brand reviews: ${errorMessage}`, 500);
    }
  }

  // --- Brand Sections ---

  async createSection(
    brandId: string,
    data: CreateSectionRequest
  ): Promise<SectionResponse> {
    try {
      const brand = await BrandModel.findById(brandId);
      if (!brand) throw new ApiError('Brand not found', 404);

      const section: BrandSection = {
        _id: new Types.ObjectId(),
        title: data.title,
        description: data.description,
        productIds: (data.productIds || []).map(id => new Types.ObjectId(id)),
        displayOrder: data.displayOrder ?? 0,
        isActive: data.isActive ?? true,
        createdAt: new Date(),
        updatedAt: new Date(),
      };

      const updatedBrand = await BrandModel.findByIdAndUpdate(
        brandId,
        { $push: { sections: section } },
        { new: true, runValidators: true }
      );

      if (!updatedBrand) throw new ApiError('Brand not found', 404);

      return this.formatSectionResponse(
        updatedBrand.sections[updatedBrand.sections.length - 1]
      );
    } catch (error) {
      if (error instanceof ApiError) throw error;
      throw new ApiError(`Failed to create section: ${error}`, 500);
    }
  }

  async updateSection(
    brandId: string,
    sectionId: string,
    data: UpdateSectionRequest
  ): Promise<SectionResponse> {
    try {
      const updateData: Record<string, unknown> = {};
      if (data.title !== undefined) updateData['sections.$.title'] = data.title;
      if (data.description !== undefined)
        updateData['sections.$.description'] = data.description;
      if (data.productIds !== undefined)
        updateData['sections.$.productIds'] = data.productIds.map(
          id => new Types.ObjectId(id)
        );
      if (data.displayOrder !== undefined)
        updateData['sections.$.displayOrder'] = data.displayOrder;
      if (data.isActive !== undefined)
        updateData['sections.$.isActive'] = data.isActive;

      updateData['sections.$.updatedAt'] = new Date();

      const updatedBrand = await BrandModel.findOneAndUpdate(
        {
          _id: new Types.ObjectId(brandId),
          'sections._id': new Types.ObjectId(sectionId),
        },
        { $set: updateData },
        { new: true, runValidators: true }
      );

      if (!updatedBrand) throw new ApiError('Brand or Section not found', 404);

      const section = updatedBrand.sections.find(
        s => s._id.toString() === sectionId
      );
      if (!section) throw new ApiError('Section not found after update', 404);

      return this.formatSectionResponse(section);
    } catch (error) {
      if (error instanceof ApiError) throw error;
      throw new ApiError(`Failed to update section: ${error}`, 500);
    }
  }

  async deleteSection(brandId: string, sectionId: string): Promise<boolean> {
    try {
      const result = await BrandModel.findOneAndUpdate(
        { _id: new Types.ObjectId(brandId) },
        { $pull: { sections: { _id: new Types.ObjectId(sectionId) } } }
      );

      return !!result;
    } catch (error) {
      throw new ApiError(`Failed to delete section: ${error}`, 500);
    }
  }

  private formatSectionResponse(section: BrandSection): SectionResponse {
    return {
      id: section._id.toString(),
      title: section.title,
      description: section.description,
      productIds: section.productIds.map(id => id.toString()),
      displayOrder: section.displayOrder,
      isActive: section.isActive,
      createdAt: section.createdAt,
      updatedAt: section.updatedAt,
    };
  }

  // --- Brand Issues (Bulk) ---

  async getBrandIssues(
    brandId: string,
    query: BrandIssuesQueryRequest
  ): Promise<BrandIssuesResponse> {
    try {
      const brand = await BrandModel.findById(brandId)
        .select({ _id: 1 })
        .lean();
      if (!brand) throw new ApiError('Brand not found', 404);

      const page = query.page || 1;
      const limit = query.limit || 10;
      const skip = (page - 1) * limit;

      // 1. Get all order IDs for this brand
      const orders = await OrderModel.find({ brand: brand._id })
        .select({ _id: 1, trackingId: 1, customer: 1, items: 1, createdAt: 1 })
        .populate('customer', 'fullName')
        .lean<
          Array<{
            _id: Types.ObjectId;
            trackingId: string;
            items: Array<{ productSnapshot: { name: string } }>;
            createdAt: Date;
            customer: { _id: Types.ObjectId; fullName: string };
          }>
        >();

      const orderMap = new Map(orders.map(o => [o._id.toString(), o]));
      const orderIds = Array.from(orderMap.keys());

      if (orderIds.length === 0) {
        return {
          issues: [],
          pagination: { page, limit, total: 0, totalPages: 0 },
        };
      }

      // 2. Query issues for these orders
      const filter: Record<string, unknown> = { orderId: { $in: orderIds } };
      if (query.status) filter.status = query.status;
      if (query.type) filter.type = query.type;
      if (query.search) {
        const regex = new RegExp(query.search, 'i');
        const matchingOrderIds = orders
          .filter(
            order =>
              regex.test(order.trackingId) ||
              regex.test(order.customer?.fullName || '') ||
              order.items.some(item =>
                regex.test(item.productSnapshot.name || '')
              )
          )
          .map(order => order._id);
        filter.$or = [
          { ticketNumber: regex },
          ...(matchingOrderIds.length
            ? [{ orderId: { $in: matchingOrderIds } }]
            : []),
        ];
      }

      const [issues, total] = await Promise.all([
        IssueModel.find(filter)
          .sort({ createdAt: -1 })
          .skip(skip)
          .limit(limit)
          .lean<
            Array<{
              _id: Types.ObjectId;
              ticketNumber: string;
              type: string;
              status: string;
              orderId: Types.ObjectId;
              orderItemIndex?: number;
              createdAt: Date;
            }>
          >(),
        IssueModel.countDocuments(filter),
      ]);

      return {
        issues: issues.map(issue => {
          const orderId = issue.orderId.toString();
          const order = orderMap.get(orderId);
          return {
            id: issue._id.toString(),
            ticketNumber: issue.ticketNumber,
            type: issue.type,
            status: issue.status,
            orderId,
            trackingId: order?.trackingId || '',
            productName:
              issue.orderItemIndex === undefined
                ? undefined
                : order?.items[issue.orderItemIndex]?.productSnapshot.name,
            orderCreatedAt: (order?.createdAt ?? issue.createdAt).toISOString(),
            customer: {
              id: order?.customer?._id?.toString() || '',
              fullName: order?.customer?.fullName || 'Unknown Customer',
            },
            createdAt: issue.createdAt.toISOString(),
          };
        }),
        pagination: {
          page,
          limit,
          total,
          totalPages: Math.ceil(total / limit),
        },
      };
    } catch (error) {
      if (error instanceof ApiError) throw error;
      throw new ApiError(`Failed to get brand issues: ${error}`, 500);
    }
  }
}

class BrandMemberService implements IBrandMemberService {
  async createBrandMember(
    brandId: string,
    data: CreateBrandMemberRequest
  ): Promise<CreateBrandMemberResponse> {
    try {
      // Verify brand exists
      const brand = await BrandModel.findById(brandId);
      if (!brand) {
        throw new ApiError('Brand not found', 404);
      }

      // Check if user already exists
      const existingUser = await UserModel.findOne({ email: data.email });
      if (existingUser) {
        throw new ApiError('User with this email already exists', 409);
      }

      // Create brand member with specific role
      const userData = {
        ...data,
        role: UserRoles.BRAND_MEMBER,
      };

      // Remove confirmPassword before saving
      // eslint-disable-next-line @typescript-eslint/no-unused-vars
      const { confirmPassword, ...userDataToSave } = userData;

      const brandMember = new UserModel(userDataToSave);
      const savedBrandMember = await brandMember.save();

      // Add to brand's members array
      await BrandModel.findByIdAndUpdate(brandId, {
        $push: { members: savedBrandMember._id },
      });

      return {
        brandMember: this.formatBrandMemberResponse(savedBrandMember),
      };
    } catch (error) {
      if (error instanceof ApiError) {
        throw error;
      }
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to create brand member: ${errorMessage}`, 500);
    }
  }

  async updateBrandMember(
    memberId: string,
    brandId: string,
    data: UpdateBrandMemberRequest
  ): Promise<BrandMemberResponse> {
    try {
      // Verify brand exists
      const brand = await BrandModel.findById(brandId);
      if (!brand) {
        throw new ApiError('Brand not found', 404);
      }

      const updatedMember = await UserModel.findOneAndUpdate(
        { _id: new Types.ObjectId(memberId), role: UserRoles.BRAND_MEMBER },
        data,
        { new: true, runValidators: true }
      );

      if (!updatedMember) {
        throw new ApiError('Brand member not found', 404);
      }

      // Verify member belongs to this brand
      if (
        !brand.members ||
        !brand.members.some(id => id.toString() === memberId)
      ) {
        throw new ApiError('Member does not belong to this brand', 403);
      }

      return this.formatBrandMemberResponse(updatedMember);
    } catch (error) {
      if (error instanceof ApiError) {
        throw error;
      }
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to update brand member: ${errorMessage}`, 500);
    }
  }

  async getBrandMemberById(
    memberId: string,
    brandId: string
  ): Promise<BrandMemberResponse | null> {
    try {
      // Verify brand exists
      const brand = await BrandModel.findById(brandId);
      if (!brand) {
        throw new ApiError('Brand not found', 404);
      }

      const memberIdObj = new Types.ObjectId(memberId);
      if (!brand.members || !brand.members.some(id => id.equals(memberIdObj))) {
        throw new ApiError('Member does not belong to this brand', 403);
      }

      const member = await UserModel.findOne({
        _id: memberIdObj,
        role: UserRoles.BRAND_MEMBER,
      });

      return member ? this.formatBrandMemberResponse(member) : null;
    } catch (error) {
      if (error instanceof ApiError) {
        throw error;
      }
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to get brand member: ${errorMessage}`, 500);
    }
  }

  async getBrandMembers(
    brandId: string,
    page: number = 1,
    limit: number = 10
  ): Promise<BrandMemberListResponse> {
    try {
      // Verify brand exists
      const brand = await BrandModel.findById(brandId);
      if (!brand) {
        throw new ApiError('Brand not found', 404);
      }

      const skip = (page - 1) * limit;

      const memberIds = brand.members || [];

      const [brandMembers, total] = await Promise.all([
        UserModel.find({
          _id: { $in: memberIds },
          role: UserRoles.BRAND_MEMBER,
        })
          .sort({ createdAt: -1 })
          .skip(skip)
          .limit(limit),
        UserModel.countDocuments({
          _id: { $in: memberIds },
          role: UserRoles.BRAND_MEMBER,
        }),
      ]);

      const totalPages = Math.ceil(total / limit);

      return {
        brandMembers: brandMembers.map(member =>
          this.formatBrandMemberResponse(member)
        ),
        pagination: {
          page,
          limit,
          total,
          totalPages,
        },
      };
    } catch (error) {
      if (error instanceof ApiError) {
        throw error;
      }
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to get brand members: ${errorMessage}`, 500);
    }
  }

  async deleteBrandMember(memberId: string, brandId: string): Promise<boolean> {
    try {
      // Verify brand exists
      const brand = await BrandModel.findById(brandId);
      if (!brand) {
        throw new ApiError('Brand not found', 404);
      }

      const memberIdObj = new Types.ObjectId(memberId);

      // Verify member belongs to this brand before deleting
      if (!brand.members || !brand.members.some(id => id.equals(memberIdObj))) {
        throw new ApiError('Member does not belong to this brand', 403);
      }

      const result = await UserModel.findOneAndDelete({
        _id: memberIdObj,
        role: UserRoles.BRAND_MEMBER,
      });

      if (result) {
        // Remove from brand's members array
        await BrandModel.findByIdAndUpdate(brandId, {
          $pull: { members: memberIdObj },
        });
      }

      return !!result;
    } catch (error) {
      if (error instanceof ApiError) {
        throw error;
      }
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to delete brand member: ${errorMessage}`, 500);
    }
  }

  private formatBrandMemberResponse(member: {
    _id: Types.ObjectId;
    fullName: string;
    email: string;
    gender: (typeof UserGender)[keyof typeof UserGender];
    phoneNumber: string;
    dob: Date;
    role: (typeof UserRoles)[keyof typeof UserRoles];
    createdAt: Date;
    updatedAt: Date;
  }): BrandMemberResponse {
    return {
      id: member._id.toString(),
      fullName: member.fullName,
      email: member.email,
      gender: member.gender,
      phoneNumber: member.phoneNumber,
      dob: member.dob,
      role: member.role,
      createdAt: member.createdAt,
      updatedAt: member.updatedAt,
    };
  }
}

export const brandService = new BrandService();
export const brandMemberService = new BrandMemberService();
