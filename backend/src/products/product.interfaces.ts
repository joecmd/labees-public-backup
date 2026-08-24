import { ProductVariant } from '@/shared/constants/product';
import {
  CreateProductRequest,
  CreateProductResponse,
  CreateProductVariantRequest,
  DeleteProductVariantRequest,
  ProductBriefResponse,
  ProductDetailedResponse,
  ProductImageUploadResult,
  ProductListResponse,
  ProductsByCategoryRequest,
  UpdateProductRequest,
  UpdateProductVariantRequest,
} from './product.models';

export interface IProductService {
  createProduct(data: CreateProductRequest): Promise<CreateProductResponse>;
  generateAiDescription(imageUrl: string, title: string): Promise<string>;
  generateProductAutofill(
    imageUrls: string[],
    title?: string
  ): Promise<import('@/gemini').ProductAutofill>;
  updateProduct(
    productId: string,
    data: UpdateProductRequest
  ): Promise<ProductBriefResponse>;
  getProductById(
    productId: string,
    locale?: string,
    localized?: boolean
  ): Promise<ProductDetailedResponse | null>;
  getAllProducts(page?: number, limit?: number): Promise<ProductListResponse>;
  getProductsByCategory(
    data: ProductsByCategoryRequest
  ): Promise<ProductListResponse>;
  deleteProduct(productId: string): Promise<boolean>;
  addImagesToProduct(productId: string, imageUrls: string[]): Promise<boolean>;
  removeImageFromProduct(productId: string, imageUrl: string): Promise<boolean>;
  updateProductImages(productId: string, imageUrls: string[]): Promise<boolean>;

  // Variant operations
  addVariantToProduct(
    data: CreateProductVariantRequest
  ): Promise<ProductBriefResponse>;
  updateProductVariant(
    data: UpdateProductVariantRequest
  ): Promise<ProductBriefResponse>;
  deleteProductVariant(
    data: DeleteProductVariantRequest
  ): Promise<ProductBriefResponse>;
  getProductVariants(productId: string): Promise<ProductVariant[]>;
}

export interface IProductImageService {
  uploadProductImages(
    files: Express.Multer.File[]
  ): Promise<ProductImageUploadResult[]>;
  validateImageFiles(files: Express.Multer.File[]): {
    isValid: boolean;
    invalidFiles: string[];
  };
}
