import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import { UserRoles } from '@/shared/constants/user';
import type { Response } from 'express';
import {
  BrandMemberParamsRequest,
  BrandParamsRequest,
  CreateBrandMemberRequest,
  CreateBrandRequest,
  CreateSectionRequest,
  SectionParamsRequest,
  UpdateBrandMemberRequest,
  UpdateBrandRequest,
  UpdateBrandPayoutDetailsRequest,
  UpdateSectionRequest,
} from './brand.models';
import { brandMemberService, brandService } from './brand.service';

class BrandController {
  async createBrand(
    req: AuthenticatedRequest & { body: CreateBrandRequest },
    res: Response
  ) {
    try {
      const result = await brandService.createBrand(req.user!.id, req.body);
      res.status(201).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getBrand(
    req: AuthenticatedRequest & { params: BrandParamsRequest },
    res: Response
  ) {
    try {
      const locale = req.locale || 'en';
      const { localized } = req.query;
      const isLocalized = localized === 'true';

      const brand = await brandService.getBrandById(
        req.params.brandId,
        locale,
        isLocalized
      );
      if (!brand) {
        return res.status(404).json({
          success: false,
          error: 'Brand not found',
        });
      }
      res.status(200).json({ success: true, data: { brand } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getMyBrand(req: AuthenticatedRequest, res: Response) {
    try {
      const locale = req.locale || 'en';
      const { localized } = req.query;
      const isLocalized = localized === 'true';

      const brand = await brandService.getBrandByOwnerId(
        req.user!.id,
        locale,
        isLocalized,
        req.user!.email
      );
      if (!brand) {
        return res.status(404).json({
          success: false,
          error: 'Brand not found',
        });
      }
      res.status(200).json({ success: true, data: { brand } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getMyPayoutDetails(req: AuthenticatedRequest, res: Response) {
    try {
      const data = await brandService.getPayoutDetails(req.user!.id);
      res.status(200).json({ success: true, data });
    } catch (error: unknown) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      const status = (error as { statusCode?: number }).statusCode ?? 500;
      res.status(status).json({ success: false, error: message });
    }
  }

  async updateMyPayoutDetails(
    req: AuthenticatedRequest & { body: UpdateBrandPayoutDetailsRequest },
    res: Response
  ) {
    try {
      const data = await brandService.updatePayoutDetails(
        req.user!.id,
        req.body
      );
      res.status(200).json({ success: true, data });
    } catch (error: unknown) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      const status = (error as { statusCode?: number }).statusCode ?? 500;
      res.status(status).json({ success: false, error: message });
    }
  }

  async getAllBrands(req: AuthenticatedRequest, res: Response) {
    try {
      const page = parseInt(req.query.page as string) || 1;
      const limit = parseInt(req.query.limit as string) || 10;
      const locale = req.locale || 'en';
      const { localized, categoryId, categoryIds, search } = req.query;
      const isLocalized = localized === 'true';

      // Parse categoryIds from array or comma-separated string to array
      const parsedCategoryIds = Array.isArray(categoryIds)
        ? (categoryIds as string[])
            .map(id => id.trim())
            .filter(id => id.length > 0)
        : typeof categoryIds === 'string'
          ? categoryIds
              .split(',')
              .map(id => id.trim())
              .filter(id => id.length > 0)
          : undefined;

      const result = await brandService.getAllBrands(
        page,
        limit,
        locale,
        isLocalized,
        categoryId as string | undefined,
        parsedCategoryIds,
        search as string | undefined
      );
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async updateBrand(
    req: AuthenticatedRequest & {
      params: BrandParamsRequest;
      body: UpdateBrandRequest;
    },
    res: Response
  ) {
    try {
      const brand = await brandService.updateBrand(
        req.params.brandId,
        req.user!.id,
        req.body,
        req.user!.role === UserRoles.ADMIN ||
          req.user!.role === UserRoles.SUPER_ADMIN
      );
      res.status(200).json({ success: true, data: { brand } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async deleteBrand(
    req: AuthenticatedRequest & { params: BrandParamsRequest },
    res: Response
  ) {
    try {
      const deleted = await brandService.deleteBrand(
        req.params.brandId,
        req.user!.id
      );
      if (!deleted) {
        return res.status(404).json({
          success: false,
          error: 'Brand not found or not owned by user',
        });
      }
      res.status(200).json({
        success: true,
        message: 'Brand deleted successfully',
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getBrandWithCategories(
    req: AuthenticatedRequest & { params: BrandParamsRequest },
    res: Response
  ) {
    try {
      const { localized } = req.query;
      const locale = req.locale || 'en';
      const isLocalized = localized === 'true';

      const result = await brandService.getBrandWithCategories(
        req.params.brandId,
        isLocalized,
        locale
      );
      if (!result) {
        return res.status(404).json({
          success: false,
          error: 'Brand not found',
        });
      }
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getBrandProducts(
    req: AuthenticatedRequest & { params: BrandParamsRequest },
    res: Response
  ) {
    try {
      const page = parseInt(req.query.page as string) || 1;
      const limit = parseInt(req.query.limit as string) || 10;
      const categoryId = req.query.categoryId as string;
      const categorySlug = req.query.categorySlug as string;
      const search = req.query.search as string | undefined;
      const { localized } = req.query;
      const locale = req.locale || 'en';

      const isLocalized = localized === 'true';

      const result = await brandService.getBrandProducts(req.params.brandId, {
        categoryId,
        categorySlug,
        page,
        limit,
        localized: isLocalized,
        locale,
        search,
      });

      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getBrandReviews(
    req: AuthenticatedRequest & { params: BrandParamsRequest },
    res: Response
  ) {
    try {
      const page = parseInt(req.query.page as string) || 1;
      const limit = parseInt(req.query.limit as string) || 10;
      const productId = req.query.productId as string | undefined;
      const rating = req.query.rating
        ? parseInt(req.query.rating as string)
        : undefined;
      const search = req.query.search as string | undefined;

      const result = await brandService.getBrandReviews(req.params.brandId, {
        page,
        limit,
        productId,
        rating,
        search,
      });
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async createSection(
    req: AuthenticatedRequest & {
      params: BrandParamsRequest;
      body: CreateSectionRequest;
    },
    res: Response
  ) {
    try {
      const result = await brandService.createSection(
        req.params.brandId,
        req.body
      );
      res.status(201).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async updateSection(
    req: AuthenticatedRequest & {
      params: SectionParamsRequest;
      body: UpdateSectionRequest;
    },
    res: Response
  ) {
    try {
      const result = await brandService.updateSection(
        req.params.brandId,
        req.params.sectionId,
        req.body
      );
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async deleteSection(
    req: AuthenticatedRequest & { params: SectionParamsRequest },
    res: Response
  ) {
    try {
      const deleted = await brandService.deleteSection(
        req.params.brandId,
        req.params.sectionId
      );
      if (!deleted) {
        return res.status(404).json({
          success: false,
          error: 'Section not found',
        });
      }
      res.status(200).json({
        success: true,
        message: 'Section deleted successfully',
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getBrandIssues(
    req: AuthenticatedRequest & { params: BrandParamsRequest },
    res: Response
  ) {
    try {
      const page = parseInt(req.query.page as string) || 1;
      const limit = parseInt(req.query.limit as string) || 10;
      const status = req.query.status as string | undefined;
      const type = req.query.type as string | undefined;
      const search = req.query.search as string | undefined;

      const result = await brandService.getBrandIssues(req.params.brandId, {
        page,
        limit,
        status,
        type,
        search,
      });

      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  // Brand member management
  async createBrandMember(
    req: AuthenticatedRequest & {
      params: BrandParamsRequest;
      body: CreateBrandMemberRequest;
    },
    res: Response
  ) {
    try {
      const result = await brandMemberService.createBrandMember(
        req.params.brandId,
        req.body
      );
      res.status(201).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getBrandMember(
    req: AuthenticatedRequest & { params: BrandMemberParamsRequest },
    res: Response
  ) {
    try {
      const member = await brandMemberService.getBrandMemberById(
        req.params.memberId,
        req.params.brandId
      );
      if (!member) {
        return res.status(404).json({
          success: false,
          error: 'Brand member not found',
        });
      }
      res.status(200).json({ success: true, data: { brandMember: member } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getBrandMembers(
    req: AuthenticatedRequest & { params: BrandParamsRequest },
    res: Response
  ) {
    try {
      const page = parseInt(req.query.page as string) || 1;
      const limit = parseInt(req.query.limit as string) || 10;

      const result = await brandMemberService.getBrandMembers(
        req.params.brandId,
        page,
        limit
      );
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async updateBrandMember(
    req: AuthenticatedRequest & {
      params: BrandMemberParamsRequest;
      body: UpdateBrandMemberRequest;
    },
    res: Response
  ) {
    try {
      const member = await brandMemberService.updateBrandMember(
        req.params.memberId,
        req.params.brandId,
        req.body
      );
      res.status(200).json({ success: true, data: { brandMember: member } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async deleteBrandMember(
    req: AuthenticatedRequest & { params: BrandMemberParamsRequest },
    res: Response
  ) {
    try {
      const deleted = await brandMemberService.deleteBrandMember(
        req.params.memberId,
        req.params.brandId
      );
      if (!deleted) {
        return res.status(404).json({
          success: false,
          error: 'Brand member not found',
        });
      }
      res.status(200).json({
        success: true,
        message: 'Brand member deleted successfully',
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }
}

export const brandController = new BrandController();
