import { z } from 'zod';

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

export const socialPaginationQuerySchema = z
  .object({
    page: z
      .string()
      .regex(/^\d+$/, 'Page must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0, 'Page must be greater than 0')
      .optional(),
    limit: z
      .string()
      .regex(/^\d+$/, 'Limit must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0 && val <= 100, 'Limit must be between 1 and 100')
      .optional(),
  })
  .openapi('SocialPaginationQueryRequest');

export const productIdParamsSchema = z
  .object({
    productId: objectIdSchema,
  })
  .openapi('ProductIdParamsRequest');

export const brandIdParamsSchema = z
  .object({
    brandId: objectIdSchema,
  })
  .openapi('BrandIdParamsRequest');
