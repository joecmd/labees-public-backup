import {
  authenticate,
  validateBody,
  validateParams,
  validateQuery,
} from '@/middlewares';
import { Router } from 'express';
import { paymentController } from './payment.controller';
import {
  createPaymentIntentSchema,
  markPaymentFailedSchema,
  markPaymentPaidSchema,
  paymentByOrderParamsSchema,
  paymentListQuerySchema,
  paymentParamsSchema,
} from './payment.validations';
import { registry } from '@/lib/swagger';

const paymentRoutes = Router();

paymentRoutes.use(authenticate);

registry.registerPath({
  method: 'get',
  path: '/payments',
  tags: ['Payments'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: paymentListQuerySchema,
  },
});
paymentRoutes.get(
  '/',
  validateQuery(paymentListQuerySchema),
  paymentController.listMyPayments.bind(paymentController)
);

registry.registerPath({
  method: 'get',
  path: '/payments/{paymentId}',
  tags: ['Payments'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: paymentParamsSchema,
  },
});
paymentRoutes.get(
  '/:paymentId',
  validateParams(paymentParamsSchema),
  paymentController.getMyPayment.bind(paymentController)
);

registry.registerPath({
  method: 'get',
  path: '/payments/order/{orderId}',
  tags: ['Payments'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: paymentByOrderParamsSchema,
  },
});
paymentRoutes.get(
  '/order/:orderId',
  validateParams(paymentByOrderParamsSchema),
  paymentController.getMyPaymentByOrder.bind(paymentController)
);

registry.registerPath({
  method: 'post',
  path: '/payments/intent',
  tags: ['Payments'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: {
      content: { 'application/json': { schema: createPaymentIntentSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
paymentRoutes.post(
  '/intent',
  validateBody(createPaymentIntentSchema),
  paymentController.createIntent.bind(paymentController)
);

registry.registerPath({
  method: 'patch',
  path: '/payments/{paymentId}/paid',
  tags: ['Payments'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: paymentParamsSchema,
    body: {
      content: { 'application/json': { schema: markPaymentPaidSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
paymentRoutes.patch(
  '/:paymentId/paid',
  validateParams(paymentParamsSchema),
  validateBody(markPaymentPaidSchema),
  paymentController.markPaid.bind(paymentController)
);

registry.registerPath({
  method: 'patch',
  path: '/payments/{paymentId}/failed',
  tags: ['Payments'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: paymentParamsSchema,
    body: {
      content: { 'application/json': { schema: markPaymentFailedSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
paymentRoutes.patch(
  '/:paymentId/failed',
  validateParams(paymentParamsSchema),
  validateBody(markPaymentFailedSchema),
  paymentController.markFailed.bind(paymentController)
);

export default paymentRoutes;
