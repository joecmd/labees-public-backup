import { adminOnly, authenticate } from '@/middlewares/auth.middleware';
import {
  validateBody,
  validateParams,
  validateQuery,
} from '@/middlewares/validation.middleware';
import { Router } from 'express';
import { bannerController } from './banner.controller';
import {
  bannerListQuerySchema,
  bannerParamsSchema,
  createBannerSchema,
  publicBannerQuerySchema,
  updateBannerSchema,
} from './banner.validations';
import { registry } from '@/lib/swagger';

const router = Router();

// === PUBLIC ROUTES ===
// Get active banners (for mobile app)
registry.registerPath({
  method: 'get',
  path: '/banners',
  tags: ['Banners'],
  responses: { 200: { description: 'Success' } },
});
router.get(
  '/',
  validateQuery(publicBannerQuerySchema),
  bannerController.getActiveBanners
);

// === ADMIN ROUTES ===
router.use(authenticate, adminOnly);

// Get all banners with pagination
registry.registerPath({
  method: 'get',
  path: '/banners/admin',
  tags: ['Banners'],
  responses: { 200: { description: 'Success' } },
});
router.get(
  '/admin',
  validateQuery(bannerListQuerySchema),
  bannerController.getAllBanners
);

// Get single banner
registry.registerPath({
  method: 'get',
  path: '/banners/admin/{bannerId}',
  tags: ['Banners'],
  responses: { 200: { description: 'Success' } },
});
router.get(
  '/admin/:bannerId',
  validateParams(bannerParamsSchema),
  bannerController.getBanner
);

// Create banner
registry.registerPath({
  method: 'post',
  path: '/banners/admin',
  tags: ['Banners'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: { content: { 'application/json': { schema: createBannerSchema } } },
  },
});
router.post(
  '/admin',
  validateBody(createBannerSchema),
  bannerController.createBanner
);

// Update banner
registry.registerPath({
  method: 'put',
  path: '/banners/admin/{bannerId}',
  tags: ['Banners'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: { content: { 'application/json': { schema: updateBannerSchema } } },
  },
});
router.put(
  '/admin/:bannerId',
  validateParams(bannerParamsSchema),
  validateBody(updateBannerSchema),
  bannerController.updateBanner
);

// Delete banner
registry.registerPath({
  method: 'delete',
  path: '/banners/admin/{bannerId}',
  tags: ['Banners'],
  responses: { 200: { description: 'Success' } },
});
router.delete(
  '/admin/:bannerId',
  validateParams(bannerParamsSchema),
  bannerController.deleteBanner
);

export default router;
