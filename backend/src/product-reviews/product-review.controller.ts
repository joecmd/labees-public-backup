import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import type { Request, Response } from 'express';
import ApiError from '@/shared/errors/api-error';
import {
  AddProductReviewRequest,
  ProductIdParams,
  ProductReviewParams,
  ProductReviewPaginationQuery,
  UpdateProductReviewRequest,
} from './product-review.models';
import { productReviewService } from './product-review.service';

class ProductReviewController {
  private getUserId(req: AuthenticatedRequest): string {
    if (!req.user?.id) {
      throw new ApiError('User not authenticated', 401);
    }

    return req.user.id;
  }

  private handleError(res: Response, error: unknown) {
    const errorMessage =
      error instanceof Error ? error.message : 'Unknown error';
    const statusCode = (error as { statusCode?: number })?.statusCode || 500;

    return res.status(statusCode).json({
      success: false,
      message: errorMessage,
    });
  }

  async getProductReviews(
    req: Request<ProductIdParams, object, object, ProductReviewPaginationQuery>,
    res: Response
  ) {
    try {
      const page = req.query.page || 1;
      const limit = req.query.limit || 20;

      const result = await productReviewService.getProductReviews(
        req.params.productId,
        page,
        limit
      );

      return res.status(200).json({
        success: true,
        data: result,
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }

  async getMyReviews(
    req: Request<object, object, object, ProductReviewPaginationQuery> &
      AuthenticatedRequest,
    res: Response
  ) {
    try {
      const result = await productReviewService.getMyReviews(
        this.getUserId(req),
        req.query.page || 1,
        req.query.limit || 20,
        req.locale || 'en'
      );

      return res.status(200).json({ success: true, data: result });
    } catch (error) {
      return this.handleError(res, error);
    }
  }

  async addProductReview(
    req: Request<ProductIdParams, object, AddProductReviewRequest> &
      AuthenticatedRequest,
    res: Response
  ) {
    try {
      const review = await productReviewService.addProductReview(
        this.getUserId(req),
        req.params.productId,
        req.body
      );

      return res.status(201).json({
        success: true,
        data: review,
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }

  async updateProductReview(
    req: Request<ProductReviewParams, object, UpdateProductReviewRequest> &
      AuthenticatedRequest,
    res: Response
  ) {
    try {
      const review = await productReviewService.updateProductReview(
        this.getUserId(req),
        req.params.productId,
        req.params.reviewId,
        req.body
      );

      return res.status(200).json({
        success: true,
        data: review,
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }

  async deleteProductReview(
    req: Request<ProductReviewParams> & AuthenticatedRequest,
    res: Response
  ) {
    try {
      await productReviewService.deleteProductReview(
        this.getUserId(req),
        req.params.productId,
        req.params.reviewId,
        req.user?.role
      );

      return res.status(200).json({
        success: true,
        message: 'Review deleted successfully.',
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }
}

export const productReviewController = new ProductReviewController();
