import {
  BannerEntityTypes,
  BannerMediaTypes,
  BannerPlacements,
  BannerSurfaces,
} from '@/entities/banner.entity';
import { extendZodWithOpenApi } from '@asteasolutions/zod-to-openapi';
import { z } from 'zod';

extendZodWithOpenApi(z);

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

// Target (entityType/entityId) is OPTIONAL — a banner can be a plain promo
// image with no tap destination. When a type is set, an id must accompany it.
const bannerBaseSchema = z.object({
  imageUrl: z.string().url('Invalid media URL'),
  surface: z
    .enum([BannerSurfaces.MOBILE, BannerSurfaces.STOREFRONT])
    .optional()
    .default(BannerSurfaces.MOBILE),
  mediaType: z
    .enum([BannerMediaTypes.IMAGE, BannerMediaTypes.VIDEO])
    .optional()
    .default(BannerMediaTypes.IMAGE),
  placement: z
    .enum(Object.values(BannerPlacements) as [string, ...string[]])
    .optional()
    .default(BannerPlacements.MOBILE_HOME),
  title: z.string().trim().max(160).optional(),
  subtitle: z.string().trim().max(500).optional(),
  buttonLabel: z.string().trim().max(80).optional(),
  linkUrl: z.string().url('Invalid link URL').max(2048).optional(),
  entityType: z
    .enum([
      BannerEntityTypes.PRODUCT,
      BannerEntityTypes.BRAND,
      BannerEntityTypes.CATEGORY,
    ])
    .nullable()
    .optional(),
  entityId: objectIdSchema.nullable().optional(),
  isActive: z.boolean().optional().default(true),
  order: z.number().int().min(0).optional().default(0),
});

export const createBannerSchema = bannerBaseSchema
  .refine(
    data =>
      (data.entityType == null && data.entityId == null) ||
      (data.entityType != null && data.entityId != null),
    {
      message: 'entityType and entityId must be set together.',
      path: ['entityId'],
    }
  )
  .refine(
    data =>
      data.surface === BannerSurfaces.STOREFRONT
        ? data.placement !== BannerPlacements.MOBILE_HOME
        : data.placement === BannerPlacements.MOBILE_HOME &&
          data.mediaType === BannerMediaTypes.IMAGE,
    {
      message:
        'Mobile banners must be images in mobileHome; storefront media must use a storefront placement.',
      path: ['placement'],
    }
  )
  .openapi('CreateBannerRequest');

export const updateBannerSchema = bannerBaseSchema
  .partial()
  .openapi('UpdateBannerRequest');

export const bannerParamsSchema = z
  .object({
    bannerId: objectIdSchema,
  })
  .openapi('BannerParamsRequest');

export const bannerListQuerySchema = z
  .object({
    page: z
      .string()
      .regex(/^\d+$/, 'Page must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0, 'Page must be greater than 0')
      .optional()
      .default(1),
    limit: z
      .string()
      .regex(/^\d+$/, 'Limit must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0 && val <= 100, 'Limit must be between 1 and 100')
      .optional()
      .default(10),
    surface: z
      .enum([BannerSurfaces.MOBILE, BannerSurfaces.STOREFRONT])
      .optional(),
  })
  .openapi('BannerListQueryRequest');

export const publicBannerQuerySchema = z
  .object({
    surface: z
      .enum([BannerSurfaces.MOBILE, BannerSurfaces.STOREFRONT])
      .optional()
      .default(BannerSurfaces.MOBILE),
  })
  .openapi('PublicBannerQueryRequest');
