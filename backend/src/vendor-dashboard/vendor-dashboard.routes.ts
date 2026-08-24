import { authenticate, brandOwnerOnly, validateQuery } from '@/middlewares';
import { Router } from 'express';
import { vendorDashboardController } from './vendor-dashboard.controller';
import { vendorDashboardQuerySchema } from './vendor-dashboard.validations';
import { registry } from '@/lib/swagger';

const router = Router();

router.use(authenticate);
router.use(brandOwnerOnly);

registry.registerPath({
  method: 'get',
  path: '/vendor/dashboard/stats',
  tags: ['Vendor-dashboards'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: vendorDashboardQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/stats',
  validateQuery(vendorDashboardQuerySchema),
  vendorDashboardController.getStats.bind(vendorDashboardController)
);

registry.registerPath({
  method: 'get',
  path: '/vendor/dashboard/sales-chart',
  tags: ['Vendor-dashboards'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: vendorDashboardQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/sales-chart',
  validateQuery(vendorDashboardQuerySchema),
  vendorDashboardController.getSalesChart.bind(vendorDashboardController)
);

registry.registerPath({
  method: 'get',
  path: '/vendor/dashboard/products-stats',
  tags: ['Vendor-dashboards'],
  responses: { 200: { description: 'Success' } },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/products-stats',
  vendorDashboardController.getProductsStats.bind(vendorDashboardController)
);

export default router;
