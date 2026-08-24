import { registry } from '@/lib/swagger';
import { validateBody, validateParams, validateQuery } from '@/middlewares';
import {
  authenticate,
  brandMemberOrOwner,
  brandOwnerOrAdmin,
  checkBrandProductCreation,
  checkProductAccess,
} from '@/middlewares/';
import type { RequestHandler } from 'express';
import { Router } from 'express';
import productReviewRoutes from '../product-reviews/product-review.routes';
import { productReviewController } from '../product-reviews/product-review.controller';
import { productReviewsPaginationQuerySchema } from '../product-reviews/product-review.validations';
import { productController } from './product.controller';
import {
  aiAutofillSchema,
  aiDescriptionSchema,
  createProductVariantSchema,
  createProductWithDiscountValidation,
  deleteProductVariantSchema,
  productListQuerySchema,
  productParamsSchema,
  productsByCategoryIdParamsSchema,
  productsByCategoryQuerySchema,
  productsByCategorySlugParamsSchema,
  updateProductSchema,
  updateProductVariantSchema,
} from './product.validations';

// Helper: bind body.productId to params for access checks
const attachProductIdFromBody =
  (key: string = 'productId'): RequestHandler =>
  (req, _res, next) => {
    const id = (req.body as Record<string, unknown>)?.[key];
    if (!id) return next(new Error(`Missing ${key} in request body`));
    req.params.productId = id as string;
    next();
  };

const router = Router();

// === PUBLIC ROUTES (No authentication required) ===
registry.registerPath({
  method: 'get',
  path: '/products',
  tags: ['Products'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: productListQuerySchema,
  },
});
router.get(
  '/',
  validateQuery(productListQuerySchema),
  productController.getAllProducts
);

registry.registerPath({
  method: 'get',
  path: '/products/reviews/me',
  tags: ['Product-reviews'],
  responses: { 200: { description: 'Current user reviews' } },
  request: { query: productReviewsPaginationQuerySchema },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/reviews/me',
  authenticate,
  validateQuery(productReviewsPaginationQuerySchema),
  productReviewController.getMyReviews.bind(productReviewController)
);

registry.registerPath({
  method: 'get',
  path: '/products/{productId}',
  tags: ['Products'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: productParamsSchema,
  },
});
router.get(
  '/:productId',
  validateParams(productParamsSchema),
  productController.getProduct
);

// Category-based product filtering routes (public)
registry.registerPath({
  method: 'get',
  path: '/products/category/{categoryId}',
  tags: ['Products'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: productsByCategoryIdParamsSchema,
    query: productsByCategoryQuerySchema,
  },
});
router.get(
  '/category/:categoryId',
  validateParams(productsByCategoryIdParamsSchema),
  validateQuery(productsByCategoryQuerySchema),
  productController.getProductsByCategory
);

registry.registerPath({
  method: 'get',
  path: '/products/category/slug/{categorySlug}',
  tags: ['Products'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: productsByCategorySlugParamsSchema,
    query: productsByCategoryQuerySchema,
  },
});
router.get(
  '/category/slug/:categorySlug',
  validateParams(productsByCategorySlugParamsSchema),
  validateQuery(productsByCategoryQuerySchema),
  productController.getProductsByCategory
);

registry.registerPath({
  method: 'get',
  path: '/products/{productId}/variants',
  tags: ['Products'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: productParamsSchema,
  },
});
router.get(
  '/:productId/variants',
  validateParams(productParamsSchema),
  productController.getProductVariants
);

router.use('/:productId/reviews', productReviewRoutes);

// === PROTECTED ROUTES (Authentication required) ===
router.use(authenticate);

// Product CRUD routes (write operations)
registry.registerPath({
  method: 'post',
  path: '/products',
  tags: ['Products'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: {
      content: {
        'application/json': { schema: createProductWithDiscountValidation },
      },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/',
  brandOwnerOrAdmin,
  validateBody(createProductWithDiscountValidation),
  checkBrandProductCreation,
  productController.createProduct
);

// On-demand AI description draft for the create-product form.
registry.registerPath({
  method: 'post',
  path: '/products/ai/description',
  tags: ['Products'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: {
      content: { 'application/json': { schema: aiDescriptionSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/ai/description',
  brandOwnerOrAdmin,
  validateBody(aiDescriptionSchema),
  productController.generateAiDescription
);

// One-tap AI autofill (name/description/colors/sizes/category/labels).
registry.registerPath({
  method: 'post',
  path: '/products/ai/autofill',
  tags: ['Products'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: { content: { 'application/json': { schema: aiAutofillSchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/ai/autofill',
  brandOwnerOrAdmin,
  validateBody(aiAutofillSchema),
  productController.generateProductAutofill
);

// Variant routes (write operations)
registry.registerPath({
  method: 'post',
  path: '/products/variants',
  tags: ['Products'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: {
      content: { 'application/json': { schema: createProductVariantSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/variants',
  brandMemberOrOwner,
  validateBody(createProductVariantSchema),
  attachProductIdFromBody('productId'),
  checkProductAccess,
  productController.addVariantToProduct
);

registry.registerPath({
  method: 'put',
  path: '/products/variants',
  tags: ['Products'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: {
      content: { 'application/json': { schema: updateProductVariantSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.put(
  '/variants',
  brandMemberOrOwner,
  validateBody(updateProductVariantSchema),
  attachProductIdFromBody('productId'),
  checkProductAccess,
  productController.updateProductVariant
);

registry.registerPath({
  method: 'delete',
  path: '/products/variants',
  tags: ['Products'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: {
      content: { 'application/json': { schema: deleteProductVariantSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.delete(
  '/variants',
  brandMemberOrOwner,
  validateBody(deleteProductVariantSchema),
  attachProductIdFromBody('productId'),
  checkProductAccess,
  productController.deleteProductVariant
);

registry.registerPath({
  method: 'put',
  path: '/products/{productId}',
  tags: ['Products'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: productParamsSchema,
    body: { content: { 'application/json': { schema: updateProductSchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.put(
  '/:productId',
  brandMemberOrOwner,
  validateParams(productParamsSchema),
  validateBody(updateProductSchema),
  checkProductAccess,
  productController.updateProduct
);

registry.registerPath({
  method: 'delete',
  path: '/products/{productId}',
  tags: ['Products'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: productParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.delete(
  '/:productId',
  brandOwnerOrAdmin,
  validateParams(productParamsSchema),
  checkProductAccess,
  productController.deleteProduct
);

export default router;
