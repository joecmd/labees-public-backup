import {
  authenticate,
  validateBody,
  validateParams,
  validateQuery,
} from '@/middlewares';
import { Router } from 'express';
import { productReviewController } from './product-review.controller';
import {
  addProductReviewSchema,
  productIdParamsSchema,
  productReviewParamsSchema,
  productReviewsPaginationQuerySchema,
  updateProductReviewSchema,
} from './product-review.validations';
import { registry } from '@/lib/swagger';

const productReviewRoutes = Router({ mergeParams: true });

registry.registerPath({
  method: 'get',
  path: '/products/{productId}/reviews',
  tags: ['Product-reviews'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: productIdParamsSchema,
    query: productReviewsPaginationQuerySchema,
  },
});
productReviewRoutes.get(
  '/',
  validateParams(productIdParamsSchema),
  validateQuery(productReviewsPaginationQuerySchema),
  productReviewController.getProductReviews.bind(productReviewController)
);

registry.registerPath({
  method: 'post',
  path: '/products/{productId}/reviews',
  tags: ['Product-reviews'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: productIdParamsSchema,
    body: {
      content: { 'application/json': { schema: addProductReviewSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
productReviewRoutes.post(
  '/',
  authenticate,
  validateParams(productIdParamsSchema),
  validateBody(addProductReviewSchema),
  productReviewController.addProductReview.bind(productReviewController)
);

registry.registerPath({
  method: 'patch',
  path: '/products/{productId}/reviews/{reviewId}',
  tags: ['Product-reviews'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: productReviewParamsSchema,
    body: {
      content: { 'application/json': { schema: updateProductReviewSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
productReviewRoutes.patch(
  '/:reviewId',
  authenticate,
  validateParams(productReviewParamsSchema),
  validateBody(updateProductReviewSchema),
  productReviewController.updateProductReview.bind(productReviewController)
);

registry.registerPath({
  method: 'delete',
  path: '/products/{productId}/reviews/{reviewId}',
  tags: ['Product-reviews'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: productReviewParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
productReviewRoutes.delete(
  '/:reviewId',
  authenticate,
  validateParams(productReviewParamsSchema),
  productReviewController.deleteProductReview.bind(productReviewController)
);

export default productReviewRoutes;
