import { authenticate, validateParams, validateQuery } from '@/middlewares';
import { Router } from 'express';
import issueRoutes from '../order-issues/issue.routes';
import { orderController } from './order.controller';
import { orderListQuerySchema, orderParamsSchema } from './order.validations';
import { registry } from '@/lib/swagger';

const router = Router();

// All order routes require authentication
router.use(authenticate);

// Customer order routes
registry.registerPath({
  method: 'get',
  path: '/orders',
  tags: ['Orders'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: orderListQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/',
  validateQuery(orderListQuerySchema),
  orderController.listOrders
);

// Order issues & cancellation routes
router.use('/', issueRoutes);

registry.registerPath({
  method: 'get',
  path: '/orders/{orderId}/tracking',
  tags: ['Orders'],
  responses: { 200: { description: 'Customer-safe delivery tracking state' } },
  request: {
    params: orderParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/:orderId/tracking',
  validateParams(orderParamsSchema),
  orderController.getOrderTracking
);

registry.registerPath({
  method: 'get',
  path: '/orders/{orderId}',
  tags: ['Orders'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: orderParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/:orderId',
  validateParams(orderParamsSchema),
  orderController.getOrder
);

export default router;
