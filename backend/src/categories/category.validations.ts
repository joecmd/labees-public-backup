import { extendZodWithOpenApi } from '@asteasolutions/zod-to-openapi';
import { z } from 'zod';

extendZodWithOpenApi(z);

// MongoDB ObjectId validation
const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

// Slug validation - only lowercase letters, numbers, and hyphens
const slugSchema = z
  .string()
  .min(1, 'Slug is required')
  .max(100, 'Slug must not exceed 100 characters')
  .regex(
    /^[a-z0-9]+(?:-[a-z0-9]+)*$/,
    'Slug must contain only lowercase letters, numbers, and hyphens'
  )
  .trim()
  .openapi('SlugRequest');

// Localized content validation
const localizedContentSchema = z
  .object({
    en: z.object({
      name: z
        .string()
        .min(1, 'English name is required')
        .max(200, 'English name must not exceed 200 characters')
        .trim(),
      description: z
        .string()
        .max(1000, 'English description must not exceed 1000 characters')
        .trim()
        .optional(),
    }),
    ar: z.object({
      name: z
        .string()
        .min(1, 'Arabic name is required')
        .max(200, 'Arabic name must not exceed 200 characters')
        .trim(),
      description: z
        .string()
        .max(1000, 'Arabic description must not exceed 1000 characters')
        .trim()
        .optional(),
    }),
  })
  .openapi('LocalizedContentRequest');

// Category creation schema
const createCategorySchema = z
  .object({
    slug: slugSchema,
    content: localizedContentSchema,
    imageUrl: z.string().url('Invalid category image URL').optional(),
    parentId: objectIdSchema.optional(),
    sortOrder: z
      .number()
      .int('Sort order must be an integer')
      .min(0, 'Sort order cannot be negative')
      .optional()
      .default(0),
  })
  .openapi('CreateCategoryRequest');

// Category update schema
const updateCategorySchema = z
  .object({
    slug: slugSchema.optional(),
    content: localizedContentSchema.optional(),
    imageUrl: z
      .string()
      .url('Invalid category image URL')
      .nullable()
      .optional(),
    parentId: objectIdSchema.nullable().optional(),
    isActive: z.boolean().optional(),
    sortOrder: z
      .number()
      .int('Sort order must be an integer')
      .min(0, 'Sort order cannot be negative')
      .optional(),
  })
  .openapi('UpdateCategoryRequest');

// Category params validation
const categoryParamsSchema = z
  .object({
    categoryId: objectIdSchema,
  })
  .openapi('CategoryParamsRequest');

// Category slug params validation
const categorySlugParamsSchema = z
  .object({
    slug: slugSchema,
  })
  .openapi('CategorySlugParamsRequest');

// Query params for category listing
const categoryListQuerySchema = z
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
    level: z
      .string()
      .regex(/^[01]$/, 'Level must be 0 or 1')
      .transform(val => parseInt(val, 10))
      .optional(),
    parentId: objectIdSchema.optional(),
  })
  .openapi('CategoryListQueryRequest');

export {
  categoryListQuerySchema,
  categoryParamsSchema,
  categorySlugParamsSchema,
  createCategorySchema,
  localizedContentSchema,
  slugSchema,
  updateCategorySchema,
};
