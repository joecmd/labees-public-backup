import { addressController } from '@/addresses/address.controller';
import {
  adminAddressParamsSchema,
  adminAddressUserParamsSchema,
  createAddressSchema,
  updateAddressSchema,
} from '@/addresses/address.validations';
import adminHelpRoutes from '@/admin-help/admin-help.routes';
import { registry } from '@/lib/swagger';
import { adminOnly, authenticate } from '@/middlewares/auth.middleware';
import {
  validateBody,
  validateParams,
  validateQuery,
} from '@/middlewares/validation.middleware';
import { Router } from 'express';
import { adminController } from './admin.controller';
import {
  adminCustomerUpdateSchema,
  adminDashboardQuerySchema,
  adminOrderIssuesQuerySchema,
  adminOrderListQuerySchema,
  adminOrderParamsSchema,
  adminOrdersStatsQuerySchema,
  adminSettingsNotificationsSchema,
  adminSettingsPaymentMethodsSchema,
  adminSettingsUpdateSchema,
  adminUpdateOrderStatusSchema,
  adminAddOrderNoteSchema,
  adminUserListQuerySchema,
  adminUserParamsSchema,
  adminUserIdParamsSchema,
  adminUserUpdateSchema,
  adminUserSuspensionSchema,
  brandOwnerListQuerySchema,
  brandOwnerParamsSchema,
  createAdminUserSchema,
  createBrandOwnerSchema,
  updateBrandOwnerSchema,
} from './admin.validations';
import { couponsEnabledSchema } from '@/coupons/coupon.validations';
import {
  brandParamsSchema,
  brandProductsQuerySchema,
} from '@/brands/brand.validations';

const router = Router();

// All admin routes require authentication and admin role
router.use(authenticate);
router.use(adminOnly);

// Brand owner CRUD routes
registry.registerPath({
  method: 'post',
  path: '/admin/brand-owners',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: {
      content: { 'application/json': { schema: createBrandOwnerSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/brand-owners',
  validateBody(createBrandOwnerSchema),
  adminController.createBrandOwner
);

registry.registerPath({
  method: 'get',
  path: '/admin/brand-owners',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: brandOwnerListQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/brand-owners',
  validateQuery(brandOwnerListQuerySchema),
  adminController.getAllBrandOwners
);

registry.registerPath({
  method: 'get',
  path: '/admin/brand-owners/{brandOwnerId}',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandOwnerParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/brand-owners/:brandOwnerId',
  validateParams(brandOwnerParamsSchema),
  adminController.getBrandOwner
);

registry.registerPath({
  method: 'put',
  path: '/admin/brand-owners/{brandOwnerId}',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandOwnerParamsSchema,
    body: {
      content: { 'application/json': { schema: updateBrandOwnerSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.put(
  '/brand-owners/:brandOwnerId',
  validateParams(brandOwnerParamsSchema),
  validateBody(updateBrandOwnerSchema),
  adminController.updateBrandOwner
);

registry.registerPath({
  method: 'delete',
  path: '/admin/brand-owners/{brandOwnerId}',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandOwnerParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.delete(
  '/brand-owners/:brandOwnerId',
  validateParams(brandOwnerParamsSchema),
  adminController.deleteBrandOwner
);

// Toggle a vendor's coupon feature access.
router.patch(
  '/brand-owners/:brandOwnerId/coupons-enabled',
  validateParams(brandOwnerParamsSchema),
  validateBody(couponsEnabledSchema),
  adminController.setBrandOwnerCouponsEnabled
);

registry.registerPath({
  method: 'get',
  path: '/admin/brand-owners/{brandOwnerId}/stats',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandOwnerParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/brand-owners/:brandOwnerId/stats',
  validateParams(brandOwnerParamsSchema),
  adminController.getBrandOwnerStats
);

registry.registerPath({
  method: 'get',
  path: '/admin/brand-owners/{brandOwnerId}/revenue',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandOwnerParamsSchema,
    query: adminOrdersStatsQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/brand-owners/:brandOwnerId/revenue',
  validateParams(brandOwnerParamsSchema),
  validateQuery(adminOrdersStatsQuerySchema),
  adminController.getBrandOwnerRevenue
);

// Admins can inspect products for brands that are still onboarding.  The
// public /brands/:brandId/products route deliberately hides those brands.
registry.registerPath({
  method: 'get',
  path: '/admin/brands/{brandId}/products',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandParamsSchema,
    query: brandProductsQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/brands/:brandId/products',
  validateParams(brandParamsSchema),
  validateQuery(brandProductsQuerySchema),
  adminController.getAdminBrandProducts
);

// Admin users routes
registry.registerPath({
  method: 'get',
  path: '/admin/users/stats',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  security: [{ bearerAuth: [] }],
});
router.get('/users/stats', adminController.getAdminUserStats);

registry.registerPath({
  method: 'get',
  path: '/admin/users',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: adminUserListQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/users',
  validateQuery(adminUserListQuerySchema),
  adminController.getAdminUsers
);

registry.registerPath({
  method: 'post',
  path: '/admin/users',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: {
      content: { 'application/json': { schema: createAdminUserSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/users',
  validateBody(createAdminUserSchema),
  adminController.createAdminUser
);

// Detail + update for a single user from the admin users list (role-agnostic:
// admins + customers; super_admin blocked in the service). Registered AFTER
// '/users/stats' so ':userId' doesn't capture the literal 'stats'.
registry.registerPath({
  method: 'get',
  path: '/admin/users/{userId}',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: { params: adminUserIdParamsSchema },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/users/:userId',
  validateParams(adminUserIdParamsSchema),
  adminController.getAdminUser
);

registry.registerPath({
  method: 'put',
  path: '/admin/users/{userId}',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: adminUserIdParamsSchema,
    body: {
      content: { 'application/json': { schema: adminUserUpdateSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.put(
  '/users/:userId',
  validateParams(adminUserIdParamsSchema),
  validateBody(adminUserUpdateSchema),
  adminController.updateAdminUser
);

router.patch(
  '/users/:userId/suspension',
  validateParams(adminUserIdParamsSchema),
  validateBody(adminUserSuspensionSchema),
  adminController.setAdminUserSuspension
);

router.get(
  '/users/:userId/audit',
  validateParams(adminUserIdParamsSchema),
  adminController.getAdminUserAudit
);

registry.registerPath({
  method: 'get',
  path: '/admin/dashboard/stats',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: adminDashboardQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/dashboard/stats',
  validateQuery(adminDashboardQuerySchema),
  adminController.getDashboardStats
);

registry.registerPath({
  method: 'get',
  path: '/admin/dashboard/sales-chart',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: adminDashboardQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/dashboard/sales-chart',
  validateQuery(adminDashboardQuerySchema),
  adminController.getDashboardSalesChart
);

registry.registerPath({
  method: 'get',
  path: '/admin/orders/stats',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: adminOrdersStatsQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/orders/stats',
  validateQuery(adminOrdersStatsQuerySchema),
  adminController.getAdminOrderStats
);

registry.registerPath({
  method: 'get',
  path: '/admin/orders/issues',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: adminOrderIssuesQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/orders/issues',
  validateQuery(adminOrderIssuesQuerySchema),
  adminController.getAdminOrderIssues
);

registry.registerPath({
  method: 'get',
  path: '/admin/orders',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: adminOrderListQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/orders',
  validateQuery(adminOrderListQuerySchema),
  adminController.getAdminOrders
);

registry.registerPath({
  method: 'get',
  path: '/admin/orders/{orderId}',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: adminOrderParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/orders/:orderId',
  validateParams(adminOrderParamsSchema),
  adminController.getAdminOrderById
);

registry.registerPath({
  method: 'patch',
  path: '/admin/orders/{orderId}/status',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: adminOrderParamsSchema,
    body: {
      content: { 'application/json': { schema: adminUpdateOrderStatusSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.patch(
  '/orders/:orderId/status',
  validateParams(adminOrderParamsSchema),
  validateBody(adminUpdateOrderStatusSchema),
  adminController.updateAdminOrderStatus
);

router.post(
  '/orders/:orderId/notes',
  validateParams(adminOrderParamsSchema),
  validateBody(adminAddOrderNoteSchema),
  adminController.addAdminOrderNote
);

// Admin customer routes
registry.registerPath({
  method: 'get',
  path: '/admin/customers/{customerId}',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: adminUserParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/customers/:customerId',
  validateParams(adminUserParamsSchema),
  adminController.getAdminCustomer
);

registry.registerPath({
  method: 'get',
  path: '/admin/customers/{customerId}/stats',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: adminUserParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/customers/:customerId/stats',
  validateParams(adminUserParamsSchema),
  adminController.getAdminCustomerStats
);

registry.registerPath({
  method: 'get',
  path: '/admin/customers/{customerId}/orders',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: adminUserParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/customers/:customerId/orders',
  validateParams(adminUserParamsSchema),
  adminController.getAdminCustomerOrders
);

registry.registerPath({
  method: 'get',
  path: '/admin/customers/{customerId}/activity',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: adminUserParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/customers/:customerId/activity',
  validateParams(adminUserParamsSchema),
  adminController.getAdminCustomerActivity
);

registry.registerPath({
  method: 'put',
  path: '/admin/customers/{customerId}',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: adminUserParamsSchema,
    body: {
      content: { 'application/json': { schema: adminCustomerUpdateSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.put(
  '/customers/:customerId',
  validateParams(adminUserParamsSchema),
  validateBody(adminCustomerUpdateSchema),
  adminController.updateAdminCustomer
);

registry.registerPath({
  method: 'delete',
  path: '/admin/customers/{customerId}',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: adminUserParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.delete(
  '/customers/:customerId',
  validateParams(adminUserParamsSchema),
  adminController.deleteAdminCustomer
);

registry.registerPath({
  method: 'get',
  path: '/admin/settings',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  security: [{ bearerAuth: [] }],
});
router.get('/settings', adminController.getSettings);

registry.registerPath({
  method: 'patch',
  path: '/admin/settings',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: {
      content: { 'application/json': { schema: adminSettingsUpdateSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.patch(
  '/settings',
  validateBody(adminSettingsUpdateSchema),
  adminController.updateSettings
);

registry.registerPath({
  method: 'patch',
  path: '/admin/settings/payment-methods',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: {
      content: {
        'application/json': { schema: adminSettingsPaymentMethodsSchema },
      },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.patch(
  '/settings/payment-methods',
  validateBody(adminSettingsPaymentMethodsSchema),
  adminController.updatePaymentMethods
);

registry.registerPath({
  method: 'patch',
  path: '/admin/settings/notifications',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: {
      content: {
        'application/json': { schema: adminSettingsNotificationsSchema },
      },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.patch(
  '/settings/notifications',
  validateBody(adminSettingsNotificationsSchema),
  adminController.updateNotificationSettings
);

router.use('/help', adminHelpRoutes);

// ─── Admin Address Management Routes ─────────────────────────────────────────
// Admins can view and manage any user's addresses by userId

registry.registerPath({
  method: 'get',
  path: '/admin/users/{userId}/addresses',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: { params: adminAddressUserParamsSchema },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/users/:userId/addresses',
  validateParams(adminAddressUserParamsSchema),
  addressController.adminGetAddresses
);

registry.registerPath({
  method: 'get',
  path: '/admin/users/{userId}/addresses/{addressId}',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: { params: adminAddressParamsSchema },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/users/:userId/addresses/:addressId',
  validateParams(adminAddressParamsSchema),
  addressController.adminGetAddress
);

registry.registerPath({
  method: 'post',
  path: '/admin/users/{userId}/addresses',
  tags: ['Admin'],
  responses: { 201: { description: 'Created' } },
  request: {
    params: adminAddressUserParamsSchema,
    body: { content: { 'application/json': { schema: createAddressSchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/users/:userId/addresses',
  validateParams(adminAddressUserParamsSchema),
  validateBody(createAddressSchema),
  addressController.adminCreateAddress
);

registry.registerPath({
  method: 'put',
  path: '/admin/users/{userId}/addresses/{addressId}',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: adminAddressParamsSchema,
    body: { content: { 'application/json': { schema: updateAddressSchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.put(
  '/users/:userId/addresses/:addressId',
  validateParams(adminAddressParamsSchema),
  validateBody(updateAddressSchema),
  addressController.adminUpdateAddress
);

registry.registerPath({
  method: 'delete',
  path: '/admin/users/{userId}/addresses/{addressId}',
  tags: ['Admin'],
  responses: { 200: { description: 'Success' } },
  request: { params: adminAddressParamsSchema },
  security: [{ bearerAuth: [] }],
});
router.delete(
  '/users/:userId/addresses/:addressId',
  validateParams(adminAddressParamsSchema),
  addressController.adminDeleteAddress
);

export default router;
