import { validateParams, validateQuery } from '@/middlewares';
import { Router } from 'express';
import { userSocialController } from './user-social.controller';
import {
  brandIdParamsSchema,
  productIdParamsSchema,
  socialPaginationQuerySchema,
} from './user-social.validations';
import { registry } from '@/lib/swagger';

const userSocialRoutes = Router();

registry.registerPath({
  method: 'get',
  path: '/users/favorites/products',
  tags: ['User-socials'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: socialPaginationQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
userSocialRoutes.get(
  '/favorites/products',
  validateQuery(socialPaginationQuerySchema),
  userSocialController.getFavoriteProducts.bind(userSocialController)
);

registry.registerPath({
  method: 'post',
  path: '/users/favorites/products/{productId}',
  tags: ['User-socials'],
  responses: { 201: { description: 'Created' } },
  request: {
    params: productIdParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
userSocialRoutes.post(
  '/favorites/products/:productId',
  validateParams(productIdParamsSchema),
  userSocialController.addFavoriteProduct.bind(userSocialController)
);

registry.registerPath({
  method: 'delete',
  path: '/users/favorites/products/{productId}',
  tags: ['User-socials'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: productIdParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
userSocialRoutes.delete(
  '/favorites/products/:productId',
  validateParams(productIdParamsSchema),
  userSocialController.removeFavoriteProduct.bind(userSocialController)
);

registry.registerPath({
  method: 'get',
  path: '/users/follows/brands',
  tags: ['User-socials'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: socialPaginationQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
userSocialRoutes.get(
  '/follows/brands',
  validateQuery(socialPaginationQuerySchema),
  userSocialController.getFollowedBrands.bind(userSocialController)
);

registry.registerPath({
  method: 'post',
  path: '/users/follows/brands/{brandId}',
  tags: ['User-socials'],
  responses: { 201: { description: 'Created' } },
  request: {
    params: brandIdParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
userSocialRoutes.post(
  '/follows/brands/:brandId',
  validateParams(brandIdParamsSchema),
  userSocialController.followBrand.bind(userSocialController)
);

registry.registerPath({
  method: 'delete',
  path: '/users/follows/brands/{brandId}',
  tags: ['User-socials'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: brandIdParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
userSocialRoutes.delete(
  '/follows/brands/:brandId',
  validateParams(brandIdParamsSchema),
  userSocialController.unfollowBrand.bind(userSocialController)
);

export default userSocialRoutes;
