import { BrandModel } from '@/entities/brand.entity';
import { CategoryModel } from '@/entities/category.entity';
import { ProductModel } from '@/entities/product.entity';
import { geminiService } from '@/gemini';
import { ProductVariant } from '@/shared/constants/product';
import ApiError from '@/shared/errors/api-error';
import { logError, logInfo } from '@/lib/logger';
import { mergeTags, normalizeTags } from '@/shared/utils';
import { Types } from 'mongoose';
import { IProductService } from './product.interfaces';
import { ProductMapper } from './product.mapper';
import {
  CreateProductRequest,
  CreateProductResponse,
  CreateProductVariantRequest,
  DeleteProductVariantRequest,
  ProductBriefResponse,
  ProductDetailedResponse,
  ProductListResponse,
  ProductsByCategoryRequest,
  UpdateProductRequest,
  UpdateProductVariantRequest,
} from './product.models';

class ProductService implements IProductService {
  private async applyPublicCatalogMode(filter: Record<string, unknown>) {
    const hasGenuineProduct = await ProductModel.exists({
      isShowcase: { $ne: true },
    });
    if (hasGenuineProduct) filter.isShowcase = { $ne: true };

    // An invitation creates an empty starter brand before the vendor finishes
    // onboarding. Keep those records available to vendor/admin flows, but
    // never expose their products through public catalog queries.
    const visibleBrandIds = await BrandModel.find({
      onboardingComplete: { $ne: false },
    }).distinct('_id');
    if (filter.brand) {
      const requestedBrandId = String(filter.brand);
      filter.brand = {
        $in: visibleBrandIds.filter(id => String(id) === requestedBrandId),
      };
    } else {
      filter.brand = { $in: visibleBrandIds };
    }
  }

  private async validateCategoryForBrand(brandId: string, categoryId: string) {
    const brand = await BrandModel.findById(brandId)
      .select('categories')
      .lean();
    if (!brand) throw new ApiError('Brand not found', 404);

    // If brand has no category restrictions, allow any category
    if (!brand.categories || brand.categories.length === 0) return;

    const category = await CategoryModel.findById(categoryId)
      .select('level parent')
      .lean();
    if (!category) throw new ApiError('Category not found', 404);

    // Resolve to the main category
    const mainCategoryId =
      category.level === 0 ? category._id : category.parent;

    const isAllowed = brand.categories.some(id =>
      id.equals(mainCategoryId as Types.ObjectId)
    );
    if (!isAllowed) {
      throw new ApiError(
        'Category is not allowed for this brand. Assign the main category to the brand first.',
        422
      );
    }
  }

  async createProduct(
    data: CreateProductRequest
  ): Promise<CreateProductResponse> {
    try {
      await this.validateCategoryForBrand(data.brandId, data.categoryId);

      const product = new ProductModel({
        ...data,
        brand: new Types.ObjectId(data.brandId),
        category: new Types.ObjectId(data.categoryId),
        imagePaths: data.images, // Use the provided image URLs
        variants: data.variants,
        labels: (data.labels ?? []).map(id => new Types.ObjectId(id)),
      });

      const savedProduct = await product.save();

      // Fire-and-forget AI tag enrichment (fail-safe): the product is already
      // saved, so a Gemini failure only logs — it never blocks/rejects create.
      void this.enrichTags(
        savedProduct._id.toString(),
        savedProduct.imagePaths?.[0] ?? '',
        savedProduct.name?.en?.name ?? '',
        savedProduct.name?.en?.name ?? ''
      );

      return {
        product: ProductMapper.toBriefResponse(savedProduct),
      };
    } catch (error) {
      if (error instanceof ApiError) throw error;
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new Error(`Failed to create product: ${errorMessage}`);
    }
  }

  /**
   * Background: seed a few `derived` tags from the title immediately, then ask
   * Gemini for the full set and merge. Best-effort — logs on failure, marks
   * aiStatus so the outcome is visible; back-fillable later.
   */
  private async enrichTags(
    productId: string,
    imageUrl: string,
    title: string,
    derivedFrom: string
  ): Promise<void> {
    // Cheap deterministic seed tags so tags are never empty even if Gemini is
    // down (split the title into word tokens).
    const derived = normalizeTags(derivedFrom.split(/[\s,/|-]+/), 'derived');
    try {
      const aiRaw = await geminiService.generateTags(imageUrl, title);
      const ai = normalizeTags(aiRaw, 'ai');
      // vendor-derived first so they win ties, then ai.
      const merged = mergeTags(derived, ai);
      await ProductModel.updateOne(
        { _id: productId },
        { $set: { tags: merged, aiStatus: 'done' } }
      );
      logInfo('[Gemini] product tags enriched', {
        productId,
        tagCount: merged.length,
      });
    } catch (error) {
      // Keep the derived seed tags; mark failed so it can be retried later.
      await ProductModel.updateOne(
        { _id: productId },
        { $set: { tags: derived, aiStatus: 'failed' } }
      ).catch(() => {});
      logError(error instanceof Error ? error : new Error(String(error)), {
        productId,
        context: 'ProductService.enrichTags',
      });
    }
  }

  /**
   * On-demand: generate a vendor-editable description draft from image + title.
   * Synchronous (the vendor is waiting on the "Generate with AI" button).
   */
  async generateAiDescription(
    imageUrl: string,
    title: string
  ): Promise<string> {
    return geminiService.generateDescription(imageUrl, title);
  }

  /**
   * On-demand one-tap autofill: infer name/description/colors/sizes/category/
   * labels from the product photo(s). Title optional. Best-effort — returns
   * partial/empty fields, never throws (the caller/UI treats it as a draft).
   */
  async generateProductAutofill(imageUrls: string[], title?: string) {
    return geminiService.generateProductAutofill(imageUrls, title);
  }

  async updateProduct(
    productId: string,
    data: UpdateProductRequest
  ): Promise<ProductBriefResponse> {
    try {
      if (data.categoryId) {
        let brandId = data.brandId;
        if (!brandId) {
          const existingProduct = await ProductModel.findById(productId)
            .select('brand')
            .lean();
          if (!existingProduct) throw new ApiError('Product not found', 404);
          brandId = existingProduct.brand.toString();
        }
        await this.validateCategoryForBrand(brandId, data.categoryId);
      }

      const updateData = {
        ...data,
        ...(data.brandId && { brand: new Types.ObjectId(data.brandId) }),
        ...(data.categoryId && {
          category: new Types.ObjectId(data.categoryId),
        }),
        ...(data.images && { imagePaths: data.images }),
        ...(data.labels !== undefined && {
          labels: data.labels.map(id => new Types.ObjectId(id)),
        }),
      };

      // Remove brandId, categoryId and images from updateData since we've converted them
      delete (
        updateData as UpdateProductRequest & {
          brandId?: string;
          categoryId?: string;
          images?: string[];
        }
      ).brandId;
      delete (
        updateData as UpdateProductRequest & {
          brandId?: string;
          categoryId?: string;
          images?: string[];
        }
      ).categoryId;
      delete (
        updateData as UpdateProductRequest & {
          brandId?: string;
          categoryId?: string;
          images?: string[];
        }
      ).images;

      const updatedProduct = await ProductModel.findByIdAndUpdate(
        productId,
        updateData,
        { new: true, runValidators: true }
      );

      if (!updatedProduct) {
        throw new Error('Product not found');
      }

      return ProductMapper.toBriefResponse(updatedProduct);
    } catch (error) {
      if (error instanceof ApiError) throw error;
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new Error(`Failed to update product: ${errorMessage}`);
    }
  }

  async getProductById(
    productId: string,
    locale: string = 'en',
    localized: boolean = true
  ): Promise<ProductDetailedResponse | null> {
    try {
      const product = await ProductModel.findById(productId)
        .populate('brand')
        .populate('category');
      if (!product) return null;

      const populatedBrand = product.brand as unknown as {
        onboardingComplete?: boolean;
      };
      const hasGenuineProduct = await ProductModel.exists({
        isShowcase: { $ne: true },
      });
      if (
        populatedBrand?.onboardingComplete === false ||
        (hasGenuineProduct && product.isShowcase)
      )
        return null;

      return product
        ? ProductMapper.toDetailedResponse(product, locale, localized)
        : null;
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new Error(`Failed to get product: ${errorMessage}`);
    }
  }

  async getAllProducts(
    page: number = 1,
    limit: number = 10,
    locale: string = 'en',
    options?: {
      categoryId?: string;
      categoryIds?: string[];
      brandId?: string;
      search?: string;
      inStock?: boolean;
    }
  ): Promise<ProductListResponse> {
    try {
      const skip = (page - 1) * limit;

      // Build filter
      const filter: Record<string, unknown> = {};

      // Normalize category filter: prefer categoryIds, fallback to categoryId
      const targetCategoryIds = options?.categoryIds?.length
        ? options.categoryIds
        : options?.categoryId
          ? [options.categoryId]
          : [];

      if (targetCategoryIds.length > 0) {
        // Expand each category to include its descendant subcategories, so a
        // ROOT category (e.g. "Men") returns products tagged to its children
        // (e.g. "Men Tops"). Without this, filtering by a root id returns 0.
        const rootIds = targetCategoryIds.map(id => new Types.ObjectId(id));
        const childIds = await CategoryModel.find({
          parent: { $in: rootIds },
        }).distinct('_id');
        filter.category = { $in: [...rootIds, ...childIds] };
      }

      // Brand filter
      if (options?.brandId) {
        filter.brand = new Types.ObjectId(options.brandId);
      }

      // Search filter
      if (options?.search) {
        filter.$or = [
          { 'name.en.name': { $regex: options.search, $options: 'i' } },
          { 'name.ar.name': { $regex: options.search, $options: 'i' } },
        ];
      }

      // Stock availability filter. Variant stock is finite by definition;
      // variantless products use base stock only when inventory tracking was
      // explicitly enabled. Legacy untracked products remain available.
      if (typeof options?.inStock === 'boolean') {
        if (options.inStock) {
          filter.$and = [
            ...(Array.isArray(filter.$and) ? filter.$and : []),
            {
              $or: [
                { variants: { $elemMatch: { stock: { $gt: 0 } } } },
                {
                  $and: [
                    {
                      $or: [
                        { variants: { $exists: false } },
                        { variants: { $size: 0 } },
                      ],
                    },
                    { inventoryTracked: true, stock: { $gt: 0 } },
                  ],
                },
                {
                  $and: [
                    {
                      $or: [
                        { variants: { $exists: false } },
                        { variants: { $size: 0 } },
                      ],
                    },
                    { inventoryTracked: { $ne: true } },
                  ],
                },
              ],
            },
          ];
        } else {
          filter.$and = [
            ...(Array.isArray(filter.$and) ? filter.$and : []),
            {
              $or: [
                // A product with variants is out of stock only when every
                // variant has zero (or missing) quantity. Do not let one
                // empty size/color combination hide another stocked one.
                {
                  $and: [
                    {
                      variants: {
                        $exists: true,
                        $ne: [],
                      },
                    },
                    {
                      variants: {
                        $not: { $elemMatch: { stock: { $gt: 0 } } },
                      },
                    },
                  ],
                },
                // Only explicitly tracked variantless products can be out of
                // stock. Missing stock is treated as zero in that mode.
                {
                  $and: [
                    {
                      $or: [
                        { variants: { $exists: false } },
                        { variants: { $size: 0 } },
                      ],
                    },
                    { inventoryTracked: true },
                    {
                      $or: [
                        { stock: { $lte: 0 } },
                        { stock: { $exists: false } },
                      ],
                    },
                  ],
                },
              ],
            },
          ];
        }
      }

      await this.applyPublicCatalogMode(filter);

      const [products, total] = await Promise.all([
        ProductModel.find(filter)
          .populate('brand')
          .populate('category')
          .sort({ createdAt: -1 })
          .skip(skip)
          .limit(limit),
        ProductModel.countDocuments(filter),
      ]);

      const totalPages = Math.ceil(total / limit);

      return {
        products: products.map(product =>
          ProductMapper.toDetailedResponse(product, locale, true)
        ),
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
      throw new Error(`Failed to get products: ${errorMessage}`);
    }
  }

  async getProductsByCategory(
    data: ProductsByCategoryRequest,
    locale: string = 'en'
  ): Promise<ProductListResponse> {
    try {
      const {
        categoryId,
        categorySlug,
        includeSubCategories = true,
        page = 1,
        limit = 10,
      } = data;
      const skip = (page - 1) * limit;

      let targetCategory;
      const categoryIds: Types.ObjectId[] = [];

      // Find the target category
      if (categoryId) {
        targetCategory = await CategoryModel.findById(categoryId);
      } else if (categorySlug) {
        targetCategory = await CategoryModel.findOne({ slug: categorySlug });
      } else {
        throw new Error('Either categoryId or categorySlug must be provided');
      }

      if (!targetCategory) {
        throw new Error('Category not found');
      }

      // Add the target category ID
      categoryIds.push(targetCategory._id!);

      // If includeSubCategories is true, find all child categories
      if (includeSubCategories) {
        const childCategories = await CategoryModel.find({
          parent: targetCategory._id,
          isActive: true,
        });
        categoryIds.push(...childCategories.map(cat => cat._id!));
      }

      // Find products that belong to these categories
      const filter: Record<string, unknown> = {
        category: { $in: categoryIds },
      };
      await this.applyPublicCatalogMode(filter);

      const [products, total] = await Promise.all([
        ProductModel.find(filter)
          .populate('brand')
          .populate('category')
          .sort({ createdAt: -1 })
          .skip(skip)
          .limit(limit),
        ProductModel.countDocuments(filter),
      ]);

      const totalPages = Math.ceil(total / limit);

      return {
        products: products.map(product =>
          ProductMapper.toDetailedResponse(product, locale, true)
        ),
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
      throw new Error(`Failed to get products by category: ${errorMessage}`);
    }
  }

  async deleteProduct(productId: string): Promise<boolean> {
    try {
      const result = await ProductModel.findByIdAndDelete(productId);
      return !!result;
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new Error(`Failed to delete product: ${errorMessage}`);
    }
  }

  async addImagesToProduct(
    productId: string,
    imageUrls: string[]
  ): Promise<boolean> {
    try {
      const result = await ProductModel.updateOne(
        { _id: new Types.ObjectId(productId) },
        { $addToSet: { imagePaths: { $each: imageUrls } } }
      );
      return result.modifiedCount > 0;
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new Error(`Failed to add images to product: ${errorMessage}`);
    }
  }

  async removeImageFromProduct(
    productId: string,
    imageUrl: string
  ): Promise<boolean> {
    try {
      const result = await ProductModel.updateOne(
        { _id: new Types.ObjectId(productId) },
        { $pull: { imagePaths: imageUrl } }
      );
      return result.modifiedCount > 0;
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new Error(`Failed to remove image from product: ${errorMessage}`);
    }
  }

  async updateProductImages(
    productId: string,
    imageUrls: string[]
  ): Promise<boolean> {
    try {
      const result = await ProductModel.updateOne(
        { _id: new Types.ObjectId(productId) },
        { $set: { imagePaths: imageUrls } }
      );
      return result.modifiedCount > 0;
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new Error(`Failed to update product images: ${errorMessage}`);
    }
  }

  async addVariantToProduct(
    data: CreateProductVariantRequest
  ): Promise<ProductBriefResponse> {
    try {
      const updatedProduct = await ProductModel.findByIdAndUpdate(
        data.productId,
        { $push: { variants: data.variant } },
        { new: true, runValidators: true }
      );

      if (!updatedProduct) {
        throw new Error('Product not found');
      }

      return ProductMapper.toBriefResponse(updatedProduct);
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new Error(`Failed to add variant to product: ${errorMessage}`);
    }
  }

  async updateProductVariant(
    data: UpdateProductVariantRequest
  ): Promise<ProductBriefResponse> {
    try {
      const product = await ProductModel.findById(data.productId);
      if (!product) {
        throw new Error('Product not found');
      }

      if (
        !product.variants ||
        data.variantIndex < 0 ||
        data.variantIndex >= product.variants.length
      ) {
        throw new Error('Variant index out of range');
      }

      // Update the variant at the specified index
      Object.assign(product.variants[data.variantIndex], data.variant);

      const updatedProduct = await product.save();

      return ProductMapper.toBriefResponse(updatedProduct);
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new Error(`Failed to update product variant: ${errorMessage}`);
    }
  }

  async deleteProductVariant(
    data: DeleteProductVariantRequest
  ): Promise<ProductBriefResponse> {
    try {
      const product = await ProductModel.findById(data.productId);
      if (!product) {
        throw new Error('Product not found');
      }

      if (
        !product.variants ||
        data.variantIndex < 0 ||
        data.variantIndex >= product.variants.length
      ) {
        throw new Error('Variant index out of range');
      }

      // Remove the variant at the specified index
      product.variants.splice(data.variantIndex, 1);

      const updatedProduct = await product.save();

      return ProductMapper.toBriefResponse(updatedProduct);
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new Error(`Failed to delete product variant: ${errorMessage}`);
    }
  }

  async getProductVariants(productId: string): Promise<ProductVariant[]> {
    try {
      const product = await ProductModel.findById(productId);
      if (!product) {
        throw new Error('Product not found');
      }

      return product.variants || [];
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new Error(`Failed to get product variants: ${errorMessage}`);
    }
  }
}

export const productService = new ProductService();
