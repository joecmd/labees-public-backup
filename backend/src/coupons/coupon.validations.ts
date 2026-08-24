import { z } from 'zod';

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

export const createCouponSchema = z
  .object({
    code: z.string().min(3).max(24).optional(),
    name: z.string().min(1, 'name is required').max(120),
    description: z.string().max(500).optional(),
    discountType: z.enum(['percentage', 'fixed', 'free_shipping']),
    value: z.number().min(0).optional().default(0),
    maxDiscountCap: z.number().min(0).nullable().optional(),
    totalUses: z.number().int().min(0).nullable().optional(),
    usesPerCustomer: z.number().int().min(1).optional().default(1),
    minOrder: z.number().min(0).nullable().optional(),
    firstOrderOnly: z.boolean().optional().default(false),
    startsAt: z.string().datetime().nullable().optional(),
    expiresAt: z.string().datetime().nullable().optional(),
    appliesTo: z
      .enum(['all', 'products', 'categories'])
      .optional()
      .default('all'),
    productIds: z.array(objectIdSchema).optional().default([]),
    categoryIds: z.array(objectIdSchema).optional().default([]),
    isActive: z.boolean().optional().default(true),
  })
  .refine(
    data =>
      data.discountType !== 'percentage' ||
      (data.value !== undefined && data.value > 0 && data.value <= 100),
    { message: 'Percentage must be between 1 and 100', path: ['value'] }
  )
  .superRefine((data, ctx) => {
    if (data.appliesTo === 'products' && data.productIds.length === 0) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'Select at least one product',
        path: ['productIds'],
      });
    }
    if (data.appliesTo === 'categories' && data.categoryIds.length === 0) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'Select at least one category',
        path: ['categoryIds'],
      });
    }
  })
  .openapi('CreateCouponRequest');

export const updateCouponSchema = z
  .object({
    code: z.string().min(3).max(24).optional(),
    name: z.string().min(1).max(120).optional(),
    description: z.string().max(500).optional(),
    discountType: z.enum(['percentage', 'fixed', 'free_shipping']).optional(),
    value: z.number().min(0).optional(),
    maxDiscountCap: z.number().min(0).nullable().optional(),
    totalUses: z.number().int().min(0).nullable().optional(),
    usesPerCustomer: z.number().int().min(1).optional(),
    minOrder: z.number().min(0).nullable().optional(),
    firstOrderOnly: z.boolean().optional(),
    startsAt: z.string().datetime().nullable().optional(),
    expiresAt: z.string().datetime().nullable().optional(),
    appliesTo: z.enum(['all', 'products', 'categories']).optional(),
    productIds: z.array(objectIdSchema).optional(),
    categoryIds: z.array(objectIdSchema).optional(),
    isActive: z.boolean().optional(),
  })
  .openapi('UpdateCouponRequest');

export const couponParamsSchema = z
  .object({ couponId: objectIdSchema })
  .openapi('CouponParamsRequest');

export const toggleCouponActiveSchema = z
  .object({ isActive: z.boolean() })
  .openapi('ToggleCouponActiveRequest');

export const validateCouponSchema = z
  .object({
    code: z.string().min(1),
    cartTotal: z.number().min(0),
    productIds: z.array(objectIdSchema).optional().default([]),
    cartLines: z
      .array(
        z.object({
          productId: objectIdSchema,
          categoryId: objectIdSchema,
          brandId: objectIdSchema.optional(),
          unitPrice: z.number().min(0),
          quantity: z.number().int().min(1),
        })
      )
      .max(200)
      .optional()
      .default([]),
  })
  .openapi('ValidateCouponRequest');

export const couponsEnabledSchema = z
  .object({ enabled: z.boolean() })
  .openapi('CouponsEnabledRequest');
