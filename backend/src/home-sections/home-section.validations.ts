import { HomeSectionTypes } from '@/entities/home-section.entity';
import { extendZodWithOpenApi } from '@asteasolutions/zod-to-openapi';
import { z } from 'zod';

extendZodWithOpenApi(z);

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

const sectionSchema = z.enum([
  HomeSectionTypes.CURATED_CAMPAIGN,
  HomeSectionTypes.POPULAR_BRANDS,
  HomeSectionTypes.HOT_PICKS,
  HomeSectionTypes.LATEST_DROPS,
  HomeSectionTypes.AVAILABLE_NOW,
  HomeSectionTypes.SHOP_THE_LOOK,
]);

const imageUrlSchema = z.string().trim().min(1).max(2048);

const homeSectionEntryBaseSchema = z.object({
  section: sectionSchema,
  entityId: objectIdSchema,
  imageUrl: imageUrlSchema.optional(),
  isActive: z.boolean().optional(),
  order: z.number().int().min(0).optional(),
});

export const createHomeSectionEntrySchema = homeSectionEntryBaseSchema.openapi(
  'CreateHomeSectionEntryRequest'
);

export const updateHomeSectionEntrySchema = homeSectionEntryBaseSchema
  .partial()
  .refine(data => Object.keys(data).length > 0, {
    message: 'At least one field must be provided',
  })
  .openapi('UpdateHomeSectionEntryRequest');

export const toggleHomeSectionEntrySchema = z
  .object({ isActive: z.boolean() })
  .openapi('ToggleHomeSectionEntryRequest');

export const reorderHomeSectionEntriesSchema = z
  .object({
    items: z
      .array(
        z.object({
          id: objectIdSchema,
          order: z.number().int().min(0),
        })
      )
      .min(1)
      .max(100),
  })
  .refine(
    data => new Set(data.items.map(item => item.id)).size === data.items.length,
    {
      message: 'Each entry may only appear once',
      path: ['items'],
    }
  )
  .openapi('ReorderHomeSectionEntriesRequest');

export const homeSectionEntryParamsSchema = z
  .object({ entryId: objectIdSchema })
  .openapi('HomeSectionEntryParamsRequest');

export const homeSectionAdminListQuerySchema = z
  .object({
    page: z
      .string()
      .regex(/^\d+$/, 'Page must be a number')
      .transform(value => Number.parseInt(value, 10))
      .refine(value => value > 0, 'Page must be greater than 0')
      .optional()
      .default(1),
    limit: z
      .string()
      .regex(/^\d+$/, 'Limit must be a number')
      .transform(value => Number.parseInt(value, 10))
      .refine(
        value => value > 0 && value <= 100,
        'Limit must be between 1 and 100'
      )
      .optional()
      .default(20),
    section: sectionSchema.optional(),
    isActive: z
      .enum(['true', 'false'])
      .transform(value => value === 'true')
      .optional(),
  })
  .openapi('HomeSectionAdminListQueryRequest');
