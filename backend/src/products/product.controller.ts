import type { Request, Response } from 'express';
import {
  CreateProductRequest,
  CreateProductVariantRequest,
  DeleteProductVariantRequest,
  ProductParamsRequest,
  UpdateProductRequest,
  UpdateProductVariantRequest,
} from './product.models';
import { productService } from './product.service';

class ProductController {
  async createProduct(
    req: Request<object, object, CreateProductRequest>,
    res: Response
  ) {
    try {
      const result = await productService.createProduct(req.body);
      res.status(201).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  /** On-demand AI description draft for the create-product form. */
  async generateAiDescription(
    req: Request<object, object, { imageUrl: string; title: string }>,
    res: Response
  ) {
    try {
      const { imageUrl, title } = req.body;
      const description = await productService.generateAiDescription(
        imageUrl,
        title
      );
      res.status(200).json({ success: true, data: { description } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  /** One-tap AI autofill for the create-product form (title optional). */
  async generateProductAutofill(
    req: Request<object, object, { imageUrls: string[]; title?: string }>,
    res: Response
  ) {
    try {
      const { imageUrls, title } = req.body;
      const autofill = await productService.generateProductAutofill(
        imageUrls,
        title
      );
      res.status(200).json({ success: true, data: autofill });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getProduct(req: Request<ProductParamsRequest>, res: Response) {
    try {
      const locale = req.locale || 'en';
      const localized = req.query.localized !== 'false';
      const product = await productService.getProductById(
        req.params.productId,
        locale,
        localized
      );
      if (!product) {
        return res.status(404).json({
          success: false,
          error: 'Product not found',
        });
      }
      res.status(200).json({ success: true, data: { product } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getAllProducts(req: Request, res: Response) {
    try {
      const page = parseInt(req.query.page as string) || 1;
      const limit = parseInt(req.query.limit as string) || 10;
      const locale = req.locale || 'en';
      const { categoryId, categoryIds, brandId, search, inStock } = req.query;

      // Parse categoryIds from comma-separated string to array
      const parsedCategoryIds = categoryIds
        ? (categoryIds as string)
            .split(',')
            .map(id => id.trim())
            .filter(id => id.length > 0)
        : undefined;

      const result = await productService.getAllProducts(page, limit, locale, {
        categoryId: categoryId as string | undefined,
        categoryIds: parsedCategoryIds,
        brandId: brandId as string | undefined,
        search: search as string | undefined,
        inStock:
          typeof inStock === 'boolean'
            ? inStock
            : inStock === 'true'
              ? true
              : inStock === 'false'
                ? false
                : undefined,
      });
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getProductsByCategory(req: Request, res: Response) {
    try {
      const { categoryId, categorySlug } = req.params;
      const page = parseInt(req.query.page as string) || 1;
      const limit = parseInt(req.query.limit as string) || 10;
      const includeSubCategories = req.query.includeSubCategories !== 'false'; // default to true
      const locale = req.locale || 'en';

      const result = await productService.getProductsByCategory(
        {
          categoryId,
          categorySlug,
          includeSubCategories,
          page,
          limit,
        },
        locale
      );

      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async updateProduct(
    req: Request<ProductParamsRequest, object, UpdateProductRequest>,
    res: Response
  ) {
    try {
      const product = await productService.updateProduct(
        req.params.productId,
        req.body
      );
      res.status(200).json({ success: true, data: { product } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async deleteProduct(req: Request<ProductParamsRequest>, res: Response) {
    try {
      const deleted = await productService.deleteProduct(req.params.productId);
      if (!deleted) {
        return res.status(404).json({
          success: false,
          error: 'Product not found',
        });
      }
      res.status(200).json({
        success: true,
        message: 'Product deleted successfully',
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  // Variant-related endpoints
  async addVariantToProduct(
    req: Request<object, object, CreateProductVariantRequest>,
    res: Response
  ) {
    try {
      const product = await productService.addVariantToProduct(req.body);
      res.status(201).json({
        success: true,
        data: { product },
        message: 'Variant added successfully',
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async updateProductVariant(
    req: Request<object, object, UpdateProductVariantRequest>,
    res: Response
  ) {
    try {
      const product = await productService.updateProductVariant(req.body);
      res.status(200).json({
        success: true,
        data: { product },
        message: 'Variant updated successfully',
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async deleteProductVariant(
    req: Request<object, object, DeleteProductVariantRequest>,
    res: Response
  ) {
    try {
      const product = await productService.deleteProductVariant(req.body);
      res.status(200).json({
        success: true,
        data: { product },
        message: 'Variant deleted successfully',
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getProductVariants(req: Request<ProductParamsRequest>, res: Response) {
    try {
      const variants = await productService.getProductVariants(
        req.params.productId
      );
      res.status(200).json({
        success: true,
        data: { variants },
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }
}

export const productController = new ProductController();
