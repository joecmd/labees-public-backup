import { PaymentMethod, PaymentStatus } from '@/shared/constants/payment';
import { z } from 'zod';

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

export const paymentParamsSchema = z
  .object({
    paymentId: objectIdSchema,
  })
  .openapi('PaymentParamsRequest');

export const paymentByOrderParamsSchema = z
  .object({
    orderId: objectIdSchema,
  })
  .openapi('PaymentByOrderParamsRequest');

export const paymentListQuerySchema = z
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
    status: z.enum(Object.values(PaymentStatus)).optional(),
    method: z.enum(Object.values(PaymentMethod)).optional(),
  })
  .openapi('PaymentListQueryRequest');

export const createPaymentIntentSchema = z
  .object({
    orderId: objectIdSchema,
    method: z.literal(PaymentMethod.CARD),
  })
  .openapi('CreatePaymentIntentRequest');

export const markPaymentPaidSchema = z
  .object({
    providerTransactionId: z
      .string()
      .trim()
      .min(3, 'providerTransactionId is required')
      .max(150),
    paidAt: z
      .string()
      .datetime({
        message: 'paidAt must be a valid ISO datetime string',
      })
      .transform(value => new Date(value))
      .optional(),
  })
  .openapi('MarkPaymentPaidRequest');

export const markPaymentFailedSchema = z
  .object({
    reason: z.string().trim().min(3).max(500),
  })
  .openapi('MarkPaymentFailedRequest');
