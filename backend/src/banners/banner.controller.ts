import type { BannerSurface } from '@/entities/banner.entity';
import type { Request, Response } from 'express';
import {
  BannerParamsRequest,
  CreateBannerRequest,
  UpdateBannerRequest,
} from './banner.models';
import { bannerService } from './banner.service';

class BannerController {
  async getActiveBanners(req: Request, res: Response) {
    try {
      const result = await bannerService.getActiveBanners(
        req.query.surface as BannerSurface | undefined
      );
      res.status(200).json({ success: true, data: result.banners });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      res.status(500).json({ success: false, error: errorMessage });
    }
  }

  // Admin: Get all banners with pagination
  async getAllBanners(req: Request, res: Response) {
    try {
      const page = parseInt(req.query.page as string) || 1;
      const limit = parseInt(req.query.limit as string) || 10;
      const result = await bannerService.getAllBanners(
        page,
        limit,
        req.query.surface as BannerSurface | undefined
      );
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      res.status(500).json({ success: false, error: errorMessage });
    }
  }

  async getBanner(req: Request<BannerParamsRequest>, res: Response) {
    try {
      const banner = await bannerService.getBannerById(req.params.bannerId);
      if (!banner) {
        return res.status(404).json({
          success: false,
          error: 'Banner not found',
        });
      }
      res.status(200).json({ success: true, data: { banner } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      res.status(500).json({ success: false, error: errorMessage });
    }
  }

  async createBanner(
    req: Request<object, object, CreateBannerRequest>,
    res: Response
  ) {
    try {
      const banner = await bannerService.createBanner(req.body);
      res.status(201).json({ success: true, data: { banner } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      res.status(500).json({ success: false, error: errorMessage });
    }
  }

  async updateBanner(
    req: Request<BannerParamsRequest, object, UpdateBannerRequest>,
    res: Response
  ) {
    try {
      const banner = await bannerService.updateBanner(
        req.params.bannerId,
        req.body
      );
      if (!banner) {
        return res.status(404).json({
          success: false,
          error: 'Banner not found',
        });
      }
      res.status(200).json({ success: true, data: { banner } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      res.status(500).json({ success: false, error: errorMessage });
    }
  }

  async deleteBanner(req: Request<BannerParamsRequest>, res: Response) {
    try {
      const deleted = await bannerService.deleteBanner(req.params.bannerId);
      if (!deleted) {
        return res.status(404).json({
          success: false,
          error: 'Banner not found',
        });
      }
      res.status(200).json({
        success: true,
        message: 'Banner deleted successfully',
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      res.status(500).json({ success: false, error: errorMessage });
    }
  }
}

export const bannerController = new BannerController();
