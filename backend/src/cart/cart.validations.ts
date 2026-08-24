import { z } from 'zod';

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

// Made-to-order measurements: dynamic label→value map (strings) + optional
// note. Bounded so a client can't stuff arbitrary data into the cart.
const measurementsSchema = z
  .object({
    values: z.record(z.string(), z.string().max(200)),
    notes: z.string().max(500).optional(),
  })
  .refine((m) => Object.keys(m.values).length <= 20, {
    message: 'Too many measurement fields',
  });

export const addToCartSchema = z
  .object({
    productId: objectIdSchema,
    variantIndex: z
      .number()
      .int()
      .min(0, 'Variant index must be non-negative')
      .optional(),
    quantity: z.number().int().min(1, 'Quantity must be at least 1'),
    measurements: measurementsSchema.optional(),
  })
  .openapi('AddToCartRequest');

// Guest-cart merge (Stage 2.5): the local items a guest built before logging in.
export const mergeCartSchema = z
  .object({
    items: z
      .array(
        z.object({
          productId: objectIdSchema,
          variantIndex: z.number().int().min(0).optional(),
          quantity: z.number().int().min(1),
          measurements: measurementsSchema.optional(),
        })
      )
      .max(100, 'Too many items to merge'),
  })
  .openapi('MergeCartRequest');

export const updateCartItemSchema = z
  .object({
    quantity: z.number().int().min(1, 'Quantity must be at least 1'),
  })
  .openapi('UpdateCartItemRequest');

export const cartItemParamsSchema = z
  .object({
    itemId: objectIdSchema,
  })
  .openapi('CartItemParamsRequest');
