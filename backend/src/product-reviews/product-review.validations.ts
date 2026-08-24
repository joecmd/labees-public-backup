import { z } from 'zod';

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

const ratingSchema = z
  .number({
    message: 'Rating must be a number',
  })
  .int('Rating must be an integer')
  .min(1, 'Rating must be between 1 and 5')
  .max(5, 'Rating must be between 1 and 5');

const titleSchema = z
  .string()
  .trim()
  .min(1, 'Title cannot be empty')
  .max(120, 'Title cannot exceed 120 characters');

const commentSchema = z
  .string()
  .trim()
  .min(1, 'Comment cannot be empty')
  .max(2000, 'Comment cannot exceed 2000 characters');

export const productIdParamsSchema = z
  .object({
    productId: objectIdSchema,
  })
  .openapi('ProductIdParamsRequest');

export const productReviewParamsSchema = z
  .object({
    productId: objectIdSchema,
    reviewId: objectIdSchema,
  })
  .openapi('ProductReviewParamsRequest');

export const productReviewsPaginationQuerySchema = z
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
  .openapi('ProductReviewsPaginationQueryRequest');

export const addProductReviewSchema = z
  .object({
    rating: ratingSchema,
    title: titleSchema,
    comment: commentSchema,
  })
  .openapi('AddProductReviewRequest');

export const updateProductReviewSchema = z
  .object({
    rating: ratingSchema.optional(),
    title: titleSchema.optional(),
    comment: commentSchema.optional(),
  })
  .refine(
    data =>
      data.rating !== undefined ||
      data.title !== undefined ||
      data.comment !== undefined,
    {
      message:
        'At least one field (rating, title, or comment) must be provided',
      path: ['rating'],
    }
  )
  .openapi('UpdateProductReviewRequest');
