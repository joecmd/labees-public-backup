import { LocalizedContent } from '@/entities/category.entity';

// Request types
type CreateCategoryRequest = {
  slug: string;
  content: LocalizedContent;
  imageUrl?: string;
  parentId?: string;
  sortOrder?: number;
};

type UpdateCategoryRequest = Partial<{
  slug: string;
  content: LocalizedContent;
  imageUrl: string | null;
  parentId: string | null;
  isActive: boolean;
  sortOrder: number;
}>;

// Response types
type CategoryResponse = {
  id: string;
  slug: string;
  content: LocalizedContent | string; // Can be full localized object or just the localized string
  imageUrl?: string | null; // Category image URL
  parent: string | null;
  level: number;
  isActive: boolean;
  sortOrder: number;
  createdAt: Date;
  updatedAt: Date;
  children?: CategoryChildResponse[];
};

type CategoryChildResponse = {
  id: string;
  slug: string;
  content: LocalizedContent | string; // Can be full localized object or just the localized string
  imageUrl?: string | null; // Category image URL
  isActive: boolean;
  sortOrder: number;
  parentId: string;
  level: number;
};

type CreateCategoryResponse = {
  category: CategoryResponse;
};

type CategoryListResponse = {
  categories: CategoryResponse[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
};

// Separated (unpaginated) response for mobile clients
type SeparatedCategoryListResponse = {
  mainCategories: CategoryResponse[];
  subCategories: CategoryChildResponse[];
};

// Params types
type CategoryParamsRequest = {
  categoryId: string;
};

type CategorySlugParamsRequest = {
  slug: string;
};

// Query types
type CategoryListQueryRequest = {
  page?: number;
  limit?: number;
  level?: number; // 0 for root, 1 for child categories
  parentId?: string;
  localized?: boolean; // true = return localized content based on Accept-Language, false = return full localized object
};

export type {
  CategoryChildResponse,
  CategoryListQueryRequest,
  CategoryListResponse,
  CategoryParamsRequest,
  CategoryResponse,
  CategorySlugParamsRequest,
  CreateCategoryRequest,
  CreateCategoryResponse,
  SeparatedCategoryListResponse,
  UpdateCategoryRequest,
};
