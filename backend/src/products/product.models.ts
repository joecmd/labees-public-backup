import { LocalizedContent } from '@/entities/category.entity';
import { ProductVariant } from '@/shared/constants/product';

// Request types
type CreateProductRequest = {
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
  labels?: string[];
  brandId: string;
  categoryId: string;
  images: string[];
  variants?: ProductVariant[];
};

type UpdateProductRequest = Partial<CreateProductRequest>;

type UploadProductImagesRequest = {
  images: Express.Multer.File[];
};

type ProductImageUploadResult = {
  id: string;
  url: string;
};

type RemoveProductImageRequest = {
  productId: string;
  imageUrl: string;
};

type UpdateProductImagesRequest = {
  productId: string;
  imageUrls: string[];
};

// Variant-related request types
type CreateProductVariantRequest = {
  productId: string;
  variant: ProductVariant;
};

type UpdateProductVariantRequest = {
  productId: string;
  variantIndex: number;
  variant: Partial<ProductVariant>;
};

type DeleteProductVariantRequest = {
  productId: string;
  variantIndex: number;
};

// Response types
type ProductBriefResponse = {
  id: string;
  name: LocalizedContent | string;
  originalPrice: number;
  discount?: number;
  discountType?: string;
  stock?: number;
  inventoryTracked?: boolean;
  lowStockThreshold?: number;
  totalStock?: number;
  inStock?: boolean;
  lowStock?: boolean;
  deliveryTime?: string;
  deliveryNotes?: string;
  minOrderQty?: number;
  maxOrderQty?: number;
  madeToOrder?: boolean;
  measurementFields?: string[];
  sizeGuideUrl?: string;
  labels?: string[];
  imagePaths: string[];
  price?: number;
  imageUrl?: string;
  createdAt: Date;
  updatedAt: Date;
};

type ProductDetailedResponse = {
  id: string;
  name: LocalizedContent | string;
  description?: LocalizedContent | string;
  originalPrice: number;
  discount?: number;
  discountType?: string;
  stock?: number;
  inventoryTracked?: boolean;
  lowStockThreshold?: number;
  totalStock?: number;
  inStock?: boolean;
  lowStock?: boolean;
  deliveryTime?: string;
  deliveryNotes?: string;
  minOrderQty?: number;
  maxOrderQty?: number;
  madeToOrder?: boolean;
  measurementFields?: string[];
  sizeGuideUrl?: string;
  labels?: string[];
  imagePaths: string[];
  price?: number;
  imageUrl?: string;
  variants?: ProductVariant[];
  category: {
    id: string;
    slug: string;
    content: LocalizedContent | string; // Can be localized object or flattened string
  };
  brand: {
    id: string;
    name: LocalizedContent | string;
    description?: LocalizedContent | string;
  };
  createdAt: Date;
  updatedAt: Date;
};

// Legacy type for backwards compatibility
type ProductResponse = ProductBriefResponse;

type CreateProductResponse = {
  product: ProductResponse;
};

type UploadProductImagesResponse = {
  message: string;
  productId?: string;
  images: ProductImageUploadResult[];
};

type ProductListResponse = {
  products: ProductDetailedResponse[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
};

type ProductBriefListResponse = {
  products: ProductBriefResponse[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
};

// Params types
type ProductParamsRequest = {
  productId: string;
};

type ProductImageParamsRequest = {
  productId: string;
  imageUrl: string;
};

// Category-based filtering types
type ProductsByCategoryRequest = {
  categoryId?: string;
  categorySlug?: string;
  includeSubCategories?: boolean;
  page?: number;
  limit?: number;
};

export type {
  CreateProductRequest,
  CreateProductResponse,
  CreateProductVariantRequest,
  DeleteProductVariantRequest,
  ProductBriefListResponse,
  ProductBriefResponse,
  ProductDetailedResponse,
  ProductImageParamsRequest,
  ProductImageUploadResult,
  ProductListResponse,
  ProductParamsRequest,
  ProductResponse,
  ProductsByCategoryRequest,
  RemoveProductImageRequest,
  UpdateProductImagesRequest,
  UpdateProductRequest,
  UpdateProductVariantRequest,
  UploadProductImagesRequest,
  UploadProductImagesResponse,
};
