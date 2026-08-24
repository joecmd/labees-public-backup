import { OrderStatus } from '@/shared/constants/orders';
import { z } from 'zod';

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

export const orderParamsSchema = z
  .object({
    orderId: objectIdSchema,
  })
  .openapi('OrderParamsRequest');

export const brandOrderParamsSchema = z
  .object({
    brandId: objectIdSchema,
    orderId: objectIdSchema,
  })
  .openapi('BrandOrderParamsRequest');

export const orderListQuerySchema = z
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
    status: z
      .enum(Object.values(OrderStatus) as [string, ...string[]])
      .optional(),
    search: z
      .string()
      .trim()
      .min(1)
      .max(100, 'Search query must not exceed 100 characters')
      .optional(),
    sort: z
      .string()
      .trim()
      .regex(/^(createdAt|total)_(asc|desc)$/)
      .optional(),
  })
  .openapi('OrderListQueryRequest');

export const updateOrderStatusSchema = z
  .object({
    status: z.enum(Object.values(OrderStatus) as [string, ...string[]], {
      message: 'Invalid order status',
    }),
  })
  .openapi('UpdateOrderStatusRequest');

// Vendor declines a pending order. Reason is optional free text (e.g.
// "out_of_stock"); comments give extra context shown to the customer/admin.
export const declineOrderSchema = z
  .object({
    reason: z
      .string()
      .trim()
      .min(1)
      .max(100, 'Reason must not exceed 100 characters')
      .optional(),
    comments: z
      .string()
      .trim()
      .max(500, 'Comments must not exceed 500 characters')
      .optional(),
  })
  .openapi('DeclineOrderRequest');
