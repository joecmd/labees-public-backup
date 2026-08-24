import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import type { Request, Response } from 'express';
import ApiError from '@/shared/errors/api-error';
import {
  BrandIdParams,
  ProductIdParams,
  UserSocialPaginationQuery,
} from './user-social.models';
import { userSocialService } from './user-social.service';

class UserSocialController {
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
      error: errorMessage,
    });
  }

  async getFavoriteProducts(
    req: Request<object, object, object, UserSocialPaginationQuery> &
      AuthenticatedRequest,
    res: Response
  ) {
    try {
      const page = req.query.page || 1;
      const limit = req.query.limit || 20;
      const locale = req.locale || 'en';

      const result = await userSocialService.getFavoriteProducts(
        this.getUserId(req),
        page,
        limit,
        locale
      );

      return res.status(200).json({
        success: true,
        data: result,
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }

  async addFavoriteProduct(
    req: Request<ProductIdParams> & AuthenticatedRequest,
    res: Response
  ) {
    try {
      await userSocialService.addFavoriteProduct(
        this.getUserId(req),
        req.params.productId
      );

      return res.status(201).json({
        success: true,
        message: 'Product added to favorites.',
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }

  async removeFavoriteProduct(
    req: Request<ProductIdParams> & AuthenticatedRequest,
    res: Response
  ) {
    try {
      await userSocialService.removeFavoriteProduct(
        this.getUserId(req),
        req.params.productId
      );

      return res.status(200).json({
        success: true,
        message: 'Product removed from favorites.',
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }

  async getFollowedBrands(
    req: Request<object, object, object, UserSocialPaginationQuery> &
      AuthenticatedRequest,
    res: Response
  ) {
    try {
      const page = req.query.page || 1;
      const limit = req.query.limit || 20;
      const locale = req.locale || 'en';

      const result = await userSocialService.getFollowedBrands(
        this.getUserId(req),
        page,
        limit,
        locale
      );

      return res.status(200).json({
        success: true,
        data: result,
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }

  async followBrand(
    req: Request<BrandIdParams> & AuthenticatedRequest,
    res: Response
  ) {
    try {
      await userSocialService.followBrand(
        this.getUserId(req),
        req.params.brandId
      );

      return res.status(201).json({
        success: true,
        message: 'Brand followed successfully.',
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }

  async unfollowBrand(
    req: Request<BrandIdParams> & AuthenticatedRequest,
    res: Response
  ) {
    try {
      await userSocialService.unfollowBrand(
        this.getUserId(req),
        req.params.brandId
      );

      return res.status(200).json({
        success: true,
        message: 'Brand unfollowed successfully.',
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }
}

export const userSocialController = new UserSocialController();
