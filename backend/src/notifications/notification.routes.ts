import { authenticate, validateBody, validateParams } from '@/middlewares';
import { adminOnly } from '@/middlewares/auth.middleware';
import { Router } from 'express';
import { notificationController } from './notification.controller';
import {
  broadcastNotificationSchema,
  deviceTokenSchema,
  notificationIdParamsSchema,
  updateNotificationSettingsSchema,
} from './notification.validations';
import { registry } from '@/lib/swagger';

const router = Router();

router.use(authenticate);

registry.registerPath({
  method: 'get',
  path: '/notifications',
  tags: ['Notifications'],
  responses: { 200: { description: 'Success' } },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/',
  notificationController.listNotifications.bind(notificationController)
);

registry.registerPath({
  method: 'get',
  path: '/notifications/unread-count',
  tags: ['Notifications'],
  responses: { 200: { description: 'Success' } },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/unread-count',
  notificationController.getUnreadCount.bind(notificationController)
);

registry.registerPath({
  method: 'patch',
  path: '/notifications/read-all',
  tags: ['Notifications'],
  responses: { 200: { description: 'Success' } },
  security: [{ bearerAuth: [] }],
});
router.patch(
  '/read-all',
  notificationController.markAllAsRead.bind(notificationController)
);

registry.registerPath({
  method: 'patch',
  path: '/notifications/{notificationId}/read',
  tags: ['Notifications'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: notificationIdParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.patch(
  '/:notificationId/read',
  validateParams(notificationIdParamsSchema),
  notificationController.markAsRead.bind(notificationController)
);

registry.registerPath({
  method: 'get',
  path: '/notifications/settings',
  tags: ['Notifications'],
  responses: { 200: { description: 'Success' } },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/settings',
  notificationController.getSettings.bind(notificationController)
);

registry.registerPath({
  method: 'patch',
  path: '/notifications/settings',
  tags: ['Notifications'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: {
      content: {
        'application/json': { schema: updateNotificationSettingsSchema },
      },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.patch(
  '/settings',
  validateBody(updateNotificationSettingsSchema),
  notificationController.updateSettings.bind(notificationController)
);

// Device-token registration for FCM push (Stage 2.3).
registry.registerPath({
  method: 'post',
  path: '/notifications/device-token',
  tags: ['Notifications'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: { content: { 'application/json': { schema: deviceTokenSchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/device-token',
  validateBody(deviceTokenSchema),
  notificationController.registerDeviceToken.bind(notificationController)
);

registry.registerPath({
  method: 'delete',
  path: '/notifications/device-token',
  tags: ['Notifications'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: { content: { 'application/json': { schema: deviceTokenSchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.delete(
  '/device-token',
  validateBody(deviceTokenSchema),
  notificationController.unregisterDeviceToken.bind(notificationController)
);

// Admin broadcast — send a push to all users with a deep-link target.
registry.registerPath({
  method: 'post',
  path: '/notifications/admin/broadcast',
  tags: ['Notifications'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: {
      content: {
        'application/json': { schema: broadcastNotificationSchema },
      },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/admin/broadcast',
  adminOnly,
  validateBody(broadcastNotificationSchema),
  notificationController.broadcast.bind(notificationController)
);

export default router;
