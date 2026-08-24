import {
  CategoryListResponse,
  CategoryResponse,
  CreateCategoryRequest,
  CreateCategoryResponse,
  UpdateCategoryRequest,
} from './category.models';

export interface ICategoryService {
  createCategory(data: CreateCategoryRequest): Promise<CreateCategoryResponse>;
  updateCategory(
    categoryId: string,
    data: UpdateCategoryRequest
  ): Promise<CategoryResponse>;
  getCategoryById(
    categoryId: string,
    language?: string,
    localized?: boolean
  ): Promise<CategoryResponse | null>;
  getCategoryBySlug(
    slug: string,
    language?: string,
    localized?: boolean
  ): Promise<CategoryResponse | null>;
  getAllCategories(
    page?: number,
    limit?: number,
    level?: number,
    parentId?: string,
    language?: string,
    localized?: boolean
  ): Promise<CategoryListResponse>;
  deleteCategory(categoryId: string): Promise<boolean>;
}
