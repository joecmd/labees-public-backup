import { z } from 'zod';

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

export const notificationIdParamsSchema = z
  .object({
    notificationId: objectIdSchema,
  })
  .openapi('NotificationIdParamsRequest');

export const deviceTokenSchema = z
  .object({
    token: z.string().min(1, 'token is required').max(4096),
  })
  .openapi('DeviceTokenRequest');

export const broadcastNotificationSchema = z
  .object({
    title: z.string().min(1, 'title is required').max(120),
    body: z.string().min(1, 'body is required').max(500),
    targetType: z
      .enum(['brand', 'product', 'category', 'none'])
      .default('none'),
    targetId: objectIdSchema.optional(),
    imageUrl: z.string().url().optional(),
  })
  .refine(
    data => data.targetType === 'none' || !!data.targetId,
    { message: 'targetId is required unless targetType is "none".', path: ['targetId'] }
  )
  .openapi('BroadcastNotificationRequest');

export const updateNotificationSettingsSchema = z
  .object({
    general: z.boolean().optional(),
    orderUpdates: z.boolean().optional(),
    newProductAlerts: z.boolean().optional(),
    deliveryUpdates: z.boolean().optional(),
  })
  .refine(
    data =>
      Object.values(data).some(
        value => value !== undefined && typeof value === 'boolean'
      ),
    {
      message: 'At least one settings field must be provided.',
      path: ['settings'],
    }
  )
  .openapi('UpdateNotificationSettingsRequest');
