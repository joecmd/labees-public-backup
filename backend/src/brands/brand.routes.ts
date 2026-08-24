import { registry } from '@/lib/swagger';
import {
  adminOnly,
  authenticate,
  brandOwnerOrAdmin,
  brandOwnerOnly,
} from '@/middlewares/auth.middleware';
import { checkBrandAccess } from '@/middlewares/brand.middleware';
import {
  validateBody,
  validateParams,
  validateQuery,
} from '@/middlewares/validation.middleware';
import { orderController } from '@/orders/order.controller';
import {
  brandOrderParamsSchema,
  declineOrderSchema,
  orderListQuerySchema,
  updateOrderStatusSchema,
} from '@/orders/order.validations';
import { Router } from 'express';
import { brandController } from './brand.controller';
import {
  brandCategoriesQuerySchema,
  brandIssuesQuerySchema,
  brandListQuerySchema,
  brandMemberParamsSchema,
  brandParamsSchema,
  brandProductsQuerySchema,
  brandReviewsQuerySchema,
  createBrandMemberSchema,
  createBrandSchema,
  createSectionSchema,
  sectionParamsSchema,
  updateBrandMemberSchema,
  updateBrandSchema,
  updateBrandPayoutDetailsSchema,
  updateSectionSchema,
} from './brand.validations';

const router = Router();

// === PUBLIC ROUTES (No authentication required) ===
registry.registerPath({
  method: 'get',
  path: '/brands',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: brandListQuerySchema,
  },
});
router.get(
  '/',
  validateQuery(brandListQuerySchema),
  brandController.getAllBrands
);

// Get my brand (requires auth to identify owner)
registry.registerPath({
  method: 'get',
  path: '/brands/me',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
});
router.get('/me', authenticate, brandOwnerOnly, brandController.getMyBrand);
router.get(
  '/me/payout-details',
  authenticate,
  brandOwnerOnly,
  brandController.getMyPayoutDetails
);
router.put(
  '/me/payout-details',
  authenticate,
  brandOwnerOnly,
  validateBody(updateBrandPayoutDetailsSchema),
  brandController.updateMyPayoutDetails
);

registry.registerPath({
  method: 'get',
  path: '/brands/{brandId}',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandParamsSchema,
  },
});
router.get(
  '/:brandId',
  validateParams(brandParamsSchema),
  brandController.getBrand
);

// Get brand with available categories
registry.registerPath({
  method: 'get',
  path: '/brands/{brandId}/categories',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandParamsSchema,
    query: brandCategoriesQuerySchema,
  },
});
router.get(
  '/:brandId/categories',
  validateParams(brandParamsSchema),
  validateQuery(brandCategoriesQuerySchema),
  brandController.getBrandWithCategories
);

// Get brand products with optional category filtering
registry.registerPath({
  method: 'get',
  path: '/brands/{brandId}/products',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandParamsSchema,
    query: brandProductsQuerySchema,
  },
});
router.get(
  '/:brandId/products',
  validateParams(brandParamsSchema),
  validateQuery(brandProductsQuerySchema),
  brandController.getBrandProducts
);

// === PROTECTED ROUTES (Authentication required) ===
router.use(authenticate);

// Brand CRUD routes (for brand owners)
registry.registerPath({
  method: 'post',
  path: '/brands',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: { content: { 'application/json': { schema: createBrandSchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/',
  brandOwnerOrAdmin,
  validateBody(createBrandSchema),
  brandController.createBrand
);

registry.registerPath({
  method: 'put',
  path: '/brands/{brandId}',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandParamsSchema,
    body: { content: { 'application/json': { schema: updateBrandSchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.put(
  '/:brandId',
  brandOwnerOrAdmin,
  checkBrandAccess,
  validateParams(brandParamsSchema),
  validateBody(updateBrandSchema),
  brandController.updateBrand
);

registry.registerPath({
  method: 'delete',
  path: '/brands/{brandId}',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.delete(
  '/:brandId',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(brandParamsSchema),
  brandController.deleteBrand
);

// Brand section management routes
registry.registerPath({
  method: 'post',
  path: '/brands/{brandId}/sections',
  tags: ['Brands'],
  responses: { 201: { description: 'Created' } },
  request: {
    params: brandParamsSchema,
    body: {
      content: { 'application/json': { schema: createSectionSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/:brandId/sections',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(brandParamsSchema),
  validateBody(createSectionSchema),
  brandController.createSection
);

registry.registerPath({
  method: 'put',
  path: '/brands/{brandId}/sections/{sectionId}',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: sectionParamsSchema,
    body: {
      content: { 'application/json': { schema: updateSectionSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.put(
  '/:brandId/sections/:sectionId',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(sectionParamsSchema),
  validateBody(updateSectionSchema),
  brandController.updateSection
);

registry.registerPath({
  method: 'delete',
  path: '/brands/{brandId}/sections/{sectionId}',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: sectionParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.delete(
  '/:brandId/sections/:sectionId',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(sectionParamsSchema),
  brandController.deleteSection
);

// Brand member management routes (for brand owners)
registry.registerPath({
  method: 'post',
  path: '/brands/{brandId}/members',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandParamsSchema,
    body: {
      content: { 'application/json': { schema: createBrandMemberSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/:brandId/members',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(brandParamsSchema),
  validateBody(createBrandMemberSchema),
  brandController.createBrandMember
);

registry.registerPath({
  method: 'get',
  path: '/brands/{brandId}/members',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandParamsSchema,
    query: brandListQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/:brandId/members',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(brandParamsSchema),
  validateQuery(brandListQuerySchema),
  brandController.getBrandMembers
);

registry.registerPath({
  method: 'get',
  path: '/brands/{brandId}/members/{memberId}',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandMemberParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/:brandId/members/:memberId',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(brandMemberParamsSchema),
  brandController.getBrandMember
);

registry.registerPath({
  method: 'put',
  path: '/brands/{brandId}/members/{memberId}',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandMemberParamsSchema,
    body: {
      content: { 'application/json': { schema: updateBrandMemberSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.put(
  '/:brandId/members/:memberId',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(brandMemberParamsSchema),
  validateBody(updateBrandMemberSchema),
  brandController.updateBrandMember
);

registry.registerPath({
  method: 'delete',
  path: '/brands/{brandId}/members/{memberId}',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandMemberParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.delete(
  '/:brandId/members/:memberId',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(brandMemberParamsSchema),
  brandController.deleteBrandMember
);

// === BRAND ORDER MANAGEMENT ROUTES ===
registry.registerPath({
  method: 'get',
  path: '/brands/{brandId}/orders',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandParamsSchema,
    query: orderListQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/:brandId/orders',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(brandParamsSchema),
  validateQuery(orderListQuerySchema),
  orderController.listBrandOrders
);

registry.registerPath({
  method: 'get',
  path: '/brands/{brandId}/issues',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandParamsSchema,
    query: brandIssuesQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/:brandId/issues',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(brandParamsSchema),
  validateQuery(brandIssuesQuerySchema),
  brandController.getBrandIssues
);

// Get reviews for all products in a brand
registry.registerPath({
  method: 'get',
  path: '/brands/{brandId}/reviews',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandParamsSchema,
    query: brandReviewsQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/:brandId/reviews',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(brandParamsSchema),
  validateQuery(brandReviewsQuerySchema),
  brandController.getBrandReviews
);

registry.registerPath({
  method: 'get',
  path: '/brands/{brandId}/orders/{orderId}',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandOrderParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/:brandId/orders/:orderId',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(brandOrderParamsSchema),
  orderController.getBrandOrder
);

registry.registerPath({
  method: 'patch',
  path: '/brands/{brandId}/orders/{orderId}/status',
  tags: ['Brands'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandOrderParamsSchema,
    body: {
      content: { 'application/json': { schema: updateOrderStatusSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.patch(
  '/:brandId/orders/:orderId/status',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(brandOrderParamsSchema),
  validateBody(updateOrderStatusSchema),
  orderController.updateOrderStatus
);

// Vendor accepts a pending order -> PREPARING
registry.registerPath({
  method: 'post',
  path: '/brands/{brandId}/orders/{orderId}/accept',
  tags: ['Brands'],
  responses: { 200: { description: 'Order accepted' } },
  request: { params: brandOrderParamsSchema },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/:brandId/orders/:orderId/accept',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(brandOrderParamsSchema),
  orderController.acceptOrder
);

// Vendor declines a pending order -> CANCELLED
registry.registerPath({
  method: 'post',
  path: '/brands/{brandId}/orders/{orderId}/decline',
  tags: ['Brands'],
  responses: { 200: { description: 'Order declined' } },
  request: {
    params: brandOrderParamsSchema,
    body: {
      content: { 'application/json': { schema: declineOrderSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/:brandId/orders/:orderId/decline',
  brandOwnerOnly,
  checkBrandAccess,
  validateParams(brandOrderParamsSchema),
  validateBody(declineOrderSchema),
  orderController.declineOrder
);

export default router;
