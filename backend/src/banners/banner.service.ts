import {
  BannerMediaTypes,
  BannerModel,
  BannerPlacements,
  BannerSurfaces,
  type BannerSurface,
} from '@/entities/banner.entity';
import logger from '@/lib/logger';
import mongoose from 'mongoose';
import {
  BannerAdminListResponse,
  BannerAdminResponse,
  BannerListResponse,
  BannerResponse,
  CreateBannerRequest,
  UpdateBannerRequest,
} from './banner.models';

class BannerService {
  async getActiveBanners(
    surface: BannerSurface = BannerSurfaces.MOBILE
  ): Promise<BannerListResponse> {
    const banners = await BannerModel.find({
      isActive: true,
      $or: [
        { surface },
        ...(surface === BannerSurfaces.MOBILE
          ? [{ surface: { $exists: false } }]
          : []),
      ],
    })
      .sort({ placement: 1, order: 1 })
      .lean();

    return {
      banners: banners.map(banner => this.toMobileResponse(banner)),
    };
  }

  async getAllBanners(
    page: number = 1,
    limit: number = 10,
    surface?: BannerSurface
  ): Promise<BannerAdminListResponse> {
    const skip = (page - 1) * limit;
    const filter = surface
      ? surface === BannerSurfaces.MOBILE
        ? { $or: [{ surface }, { surface: { $exists: false } }] }
        : { surface }
      : {};
    const [banners, total] = await Promise.all([
      BannerModel.find(filter)
        .sort({ surface: 1, placement: 1, order: 1, createdAt: -1 })
        .skip(skip)
        .limit(limit)
        .lean(),
      BannerModel.countDocuments(filter),
    ]);

    return {
      banners: banners.map(banner => this.toAdminResponse(banner)),
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async getBannerById(bannerId: string): Promise<BannerAdminResponse | null> {
    const banner = await BannerModel.findById(bannerId).lean();
    if (!banner) return null;
    return this.toAdminResponse(banner);
  }

  async createBanner(data: CreateBannerRequest): Promise<BannerAdminResponse> {
    const banner = new BannerModel({
      imageUrl: data.imageUrl,
      surface: data.surface ?? BannerSurfaces.MOBILE,
      mediaType: data.mediaType ?? BannerMediaTypes.IMAGE,
      placement: data.placement ?? BannerPlacements.MOBILE_HOME,
      title: data.title,
      subtitle: data.subtitle,
      buttonLabel: data.buttonLabel,
      linkUrl: data.linkUrl,
      entityType: data.entityType ?? undefined,
      entityId: data.entityId
        ? new mongoose.Types.ObjectId(data.entityId)
        : undefined,
      isActive: data.isActive ?? true,
      order: data.order ?? 0,
    });

    await banner.save();
    await this.deactivateOtherStorefrontOverrides(banner.toObject());
    logger.info(`Banner created with ID: ${banner.id}`);
    return this.toAdminResponse(banner.toObject());
  }

  async updateBanner(
    bannerId: string,
    data: UpdateBannerRequest
  ): Promise<BannerAdminResponse | null> {
    const updateData: Record<string, unknown> = {};

    if (data.imageUrl !== undefined) updateData.imageUrl = data.imageUrl;
    if (data.surface !== undefined) updateData.surface = data.surface;
    if (data.mediaType !== undefined) updateData.mediaType = data.mediaType;
    if (data.placement !== undefined) updateData.placement = data.placement;
    if (data.title !== undefined) updateData.title = data.title;
    if (data.subtitle !== undefined) updateData.subtitle = data.subtitle;
    if (data.buttonLabel !== undefined)
      updateData.buttonLabel = data.buttonLabel;
    if (data.linkUrl !== undefined) updateData.linkUrl = data.linkUrl;
    if (data.entityType !== undefined) updateData.entityType = data.entityType;
    if (data.entityId !== undefined) {
      updateData.entityId = data.entityId
        ? new mongoose.Types.ObjectId(data.entityId)
        : null;
    }
    if (data.isActive !== undefined) updateData.isActive = data.isActive;
    if (data.order !== undefined) updateData.order = data.order;

    const banner = await BannerModel.findByIdAndUpdate(bannerId, updateData, {
      new: true,
    }).lean();

    if (!banner) return null;
    await this.deactivateOtherStorefrontOverrides(banner);
    logger.info(`Banner updated with ID: ${bannerId}`);
    return this.toAdminResponse(banner);
  }

  async deleteBanner(bannerId: string): Promise<boolean> {
    const result = await BannerModel.findByIdAndDelete(bannerId);
    if (result) {
      logger.info(`Banner deleted with ID: ${bannerId}`);
      return true;
    }
    return false;
  }

  /**
   * Storefront placements are single visual slots, unlike the mobile-home
   * banner carousel. Saving an active storefront override therefore retires
   * any older active record for the same slot. This makes the result
   * deterministic and lets the retired record remain available for audit or
   * rollback instead of deleting it.
   */
  private async deactivateOtherStorefrontOverrides(
    banner: Record<string, unknown>
  ): Promise<void> {
    if (
      banner.surface !== BannerSurfaces.STOREFRONT ||
      banner.isActive !== true ||
      banner._id == null
    ) {
      return;
    }

    const result = await BannerModel.updateMany(
      {
        _id: { $ne: banner._id },
        surface: BannerSurfaces.STOREFRONT,
        placement: banner.placement,
        isActive: true,
      },
      { $set: { isActive: false } }
    );

    if (result.modifiedCount > 0) {
      logger.info(
        `Retired ${result.modifiedCount} older active storefront override(s) for ${String(banner.placement)}`
      );
    }
  }

  private toMobileResponse(banner: Record<string, unknown>): BannerResponse {
    const hasAction = banner.entityType != null && banner.entityId != null;
    return {
      id: String(banner._id),
      imageUrl: banner.imageUrl as string,
      surface: (banner.surface as 'mobile' | 'storefront') ?? 'mobile',
      mediaType: (banner.mediaType as 'image' | 'video') ?? 'image',
      placement: (banner.placement as string) ?? 'mobileHome',
      title: banner.title as string | undefined,
      subtitle: banner.subtitle as string | undefined,
      buttonLabel: banner.buttonLabel as string | undefined,
      linkUrl: banner.linkUrl as string | undefined,
      ...(hasAction && {
        action: {
          type: banner.entityType as 'product' | 'brand' | 'category',
          entityId: String(banner.entityId),
        },
      }),
      isActive: banner.isActive as boolean,
      order: banner.order as number,
    };
  }

  private toAdminResponse(
    banner: Record<string, unknown>
  ): BannerAdminResponse {
    return {
      id: String(banner._id),
      imageUrl: banner.imageUrl as string,
      surface: (banner.surface as 'mobile' | 'storefront') ?? 'mobile',
      mediaType: (banner.mediaType as 'image' | 'video') ?? 'image',
      placement: (banner.placement as string) ?? 'mobileHome',
      title: banner.title as string | undefined,
      subtitle: banner.subtitle as string | undefined,
      buttonLabel: banner.buttonLabel as string | undefined,
      linkUrl: banner.linkUrl as string | undefined,
      entityType: banner.entityType as
        | 'product'
        | 'brand'
        | 'category'
        | undefined,
      entityId: banner.entityId == null ? undefined : String(banner.entityId),
      isActive: banner.isActive as boolean,
      order: banner.order as number,
      createdAt: (banner.createdAt as Date).toISOString(),
      updatedAt: (banner.updatedAt as Date).toISOString(),
    };
  }
}

export const bannerService = new BannerService();
