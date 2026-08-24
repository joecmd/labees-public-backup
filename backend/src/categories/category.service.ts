import { CategoryModel } from '@/entities/category.entity';
import { ProductModel } from '@/entities/product.entity';
import ApiError from '@/shared/errors/api-error';
import mongoose from 'mongoose';
import logger from '../lib/logger';
import { ICategoryService } from './category.interfaces';
import { CategoryMapper } from './category.mapper';
import {
  CategoryListResponse,
  CategoryResponse,
  CreateCategoryRequest,
  CreateCategoryResponse,
  SeparatedCategoryListResponse,
  UpdateCategoryRequest,
} from './category.models';

class CategoryService implements ICategoryService {
  async createCategory(
    data: CreateCategoryRequest
  ): Promise<CreateCategoryResponse> {
    try {
      // Check if slug already exists
      const existingCategory = await CategoryModel.findOne({ slug: data.slug });
      if (existingCategory) {
        throw new ApiError('Category with this slug already exists', 409);
      }

      // Validate parent if provided
      if (data.parentId) {
        const parent = await CategoryModel.findById(data.parentId);
        if (!parent) {
          throw new ApiError('Parent category not found', 404);
        }

        // Check if parent is root level (level 0) - we only allow 2 levels
        if (parent.level >= 1) {
          throw new ApiError(
            'Maximum category depth exceeded. Only 2 levels allowed.',
            400
          );
        }
      }

      const categoryData = {
        slug: data.slug,
        content: data.content,
        imageUrl: data.imageUrl ?? null,
        parent: data.parentId
          ? new mongoose.Types.ObjectId(data.parentId)
          : null,
        level: data.parentId ? 1 : 0, // Will be set by pre-save middleware
        isActive: true,
        sortOrder: data.sortOrder || 0,
      };

      const category = new CategoryModel(categoryData);
      const savedCategory = await category.save();

      return {
        category: CategoryMapper.toDetailedResponse(savedCategory),
      };
    } catch (error: unknown) {
      if (error instanceof ApiError) {
        throw error;
      }
      throw new ApiError('Failed to create category', 500);
    }
  }

  async updateCategory(
    categoryId: string,
    data: UpdateCategoryRequest
  ): Promise<CategoryResponse> {
    try {
      const category = await CategoryModel.findById(categoryId);
      if (!category) {
        throw new ApiError('Category not found', 404);
      }

      // Check if slug is being updated and if it conflicts
      if (data.slug && data.slug !== category.slug) {
        const existingCategory = await CategoryModel.findOne({
          slug: data.slug,
          _id: { $ne: categoryId },
        });
        if (existingCategory) {
          throw new ApiError('Category with this slug already exists', 409);
        }
      }

      // Validate parent if being updated
      if (data.parentId !== undefined) {
        if (data.parentId) {
          const parent = await CategoryModel.findById(data.parentId);
          if (!parent) {
            throw new ApiError('Parent category not found', 404);
          }

          // Prevent setting self as parent
          if (data.parentId === categoryId) {
            throw new ApiError('Category cannot be its own parent', 400);
          }

          // Check depth limitation
          if (parent.level >= 1) {
            throw new ApiError('Maximum category depth exceeded', 400);
          }
        }
      }

      // Update category
      Object.assign(category, data);
      const updatedCategory = await category.save();

      return CategoryMapper.toDetailedResponse(updatedCategory);
    } catch (error: unknown) {
      if (error instanceof ApiError) {
        throw error;
      }
      throw new ApiError('Failed to update category', 500);
    }
  }

  async getCategoryById(
    categoryId: string,
    language = 'en',
    localized = false
  ): Promise<CategoryResponse | null> {
    try {
      const category = await CategoryModel.findById(categoryId);

      if (!category) return null;

      // Manually populate children since we're using a virtual populate
      const children = await CategoryModel.find({
        parent: categoryId,
        isActive: true,
      }).sort({ sortOrder: 1 });

      const categoryWithChildren = {
        ...category.toObject(),
        children: children,
      };

      return CategoryMapper.toDetailedResponse(
        categoryWithChildren,
        true,
        language,
        localized
      );
    } catch (error: unknown) {
      if (error instanceof ApiError) {
        throw error;
      }

      throw new ApiError('Failed to get category', 500);
    }
  }

  async getCategoryBySlug(
    slug: string,
    language = 'en',
    localized = false
  ): Promise<CategoryResponse | null> {
    try {
      const category = await CategoryModel.findOne({ slug });

      if (!category) return null;

      // Get children if this is a root category
      const children = await CategoryModel.find({
        parent: category._id,
        isActive: true,
      }).sort({ sortOrder: 1 });

      const categoryWithChildren = {
        ...category.toObject(),
        children: children,
      };

      return CategoryMapper.toDetailedResponse(
        categoryWithChildren,
        true,
        language,
        localized
      );
    } catch (error: unknown) {
      if (error instanceof ApiError) {
        throw error;
      }

      throw new ApiError('Failed to get category by slug', 500);
    }
  }

  async getAllCategories(
    page = 1,
    limit = 10,
    level?: number,
    parentId?: string,
    language = 'en',
    localized = false
  ): Promise<CategoryListResponse> {
    try {
      const filter: Record<string, boolean | number | mongoose.Types.ObjectId> =
        { isActive: true };

      if (level !== undefined) {
        filter.level = level;
      }

      if (parentId) {
        filter.parent = new mongoose.Types.ObjectId(parentId);
      }

      const skip = (page - 1) * limit;
      const [categories, total] = await Promise.all([
        CategoryModel.find(filter)
          .sort({ level: 1, sortOrder: 1 })
          .skip(skip)
          .limit(limit)
          .lean(),
        CategoryModel.countDocuments(filter),
      ]);

      return {
        categories: CategoryMapper.toDetailedResponseArray(
          categories,
          false,
          language,
          localized
        ),
        pagination: {
          page,
          limit,
          total,
          totalPages: Math.ceil(total / limit),
        },
      };
    } catch (error) {
      if (error instanceof ApiError) {
        logger.error(`Error in getAllCategories: ${error.message}`);
        throw error;
      }

      throw new ApiError('Failed to get categories', 500);
    }
  }

  async deleteCategory(categoryId: string): Promise<boolean> {
    try {
      const category = await CategoryModel.findById(categoryId);
      if (!category) {
        throw new ApiError('Category not found', 404);
      }

      // Check if category has children
      const children = await CategoryModel.find({ parent: category._id });
      if (children.length > 0) {
        throw new ApiError(
          'Cannot delete category with children. Please delete children first.',
          400
        );
      }

      await CategoryModel.deleteOne({ _id: categoryId });
      return true;
    } catch (error: unknown) {
      if (error instanceof ApiError) {
        throw error;
      }
      throw new ApiError('Failed to delete category', 500);
    }
  }

  /**
   * Get all categories separated into main categories (level 0) and sub categories (level 1)
   * This endpoint returns all categories without pagination for mobile client convenience
   */
  async getCategoriesSeparated(
    language = 'en',
    localized = false
  ): Promise<SeparatedCategoryListResponse> {
    try {
      // Fetch all active categories
      const [mainCategories, subCategories, productCategoryIds] =
        await Promise.all([
          CategoryModel.find({ isActive: true, level: 0 })
            .sort({ sortOrder: 1 })
            .lean(),
          CategoryModel.find({ isActive: true, level: 1 })
            .sort({ sortOrder: 1 })
            .lean(),
          ProductModel.distinct('category'),
        ]);

      // Customer category browsing must never lead to an empty page. Admins
      // still receive the complete taxonomy from the regular category list;
      // only the mobile-friendly separated response hides unused branches.
      const usedCategoryIds = new Set(productCategoryIds.map(String));
      const visibleSubCategories = subCategories.filter(category =>
        usedCategoryIds.has(String(category._id))
      );
      const visibleParentIds = new Set(
        visibleSubCategories.map(category => String(category.parent))
      );
      const visibleMainCategories = mainCategories.filter(
        category =>
          usedCategoryIds.has(String(category._id)) ||
          visibleParentIds.has(String(category._id))
      );

      return {
        mainCategories: CategoryMapper.toDetailedResponseArray(
          visibleMainCategories,
          false,
          language,
          localized
        ),
        subCategories:
          visibleMainCategories.length > 0
            ? visibleSubCategories.map(cat =>
                CategoryMapper.toChildResponse(cat, language, localized)
              )
            : [],
      };
    } catch (error) {
      if (error instanceof ApiError) {
        logger.error(`Error in getCategoriesSeparated: ${error.message}`);
        throw error;
      }

      throw new ApiError('Failed to get separated categories', 500);
    }
  }
}

export const categoryService = new CategoryService();
