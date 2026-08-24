import { authenticate, validateBody, validateParams } from '@/middlewares';
import { Router } from 'express';
import { cartController } from './cart.controller';
import {
  addToCartSchema,
  cartItemParamsSchema,
  mergeCartSchema,
  updateCartItemSchema,
} from './cart.validations';
import { registry } from '@/lib/swagger';

const router = Router();

// All cart routes require authentication
router.use(authenticate);

// GET /cart - Get cart grouped by brand
registry.registerPath({
  method: 'get',
  path: '/cart',
  tags: ['Carts'],
  responses: { 200: { description: 'Success' } },
  security: [{ bearerAuth: [] }],
});
router.get('/', cartController.getCart);

// POST /cart/items - Add item to cart
registry.registerPath({
  method: 'post',
  path: '/cart/items',
  tags: ['Carts'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: { content: { 'application/json': { schema: addToCartSchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.post('/items', validateBody(addToCartSchema), cartController.addItem);

// POST /cart/merge - Merge a guest's local cart into the user's cart on login
registry.registerPath({
  method: 'post',
  path: '/cart/merge',
  tags: ['Carts'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: { content: { 'application/json': { schema: mergeCartSchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.post('/merge', validateBody(mergeCartSchema), cartController.mergeCart);

// PATCH /cart/items/:itemId - Update item quantity
registry.registerPath({
  method: 'patch',
  path: '/cart/items/{itemId}',
  tags: ['Carts'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: cartItemParamsSchema,
    body: { content: { 'application/json': { schema: updateCartItemSchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.patch(
  '/items/:itemId',
  validateParams(cartItemParamsSchema),
  validateBody(updateCartItemSchema),
  cartController.updateItem
);

// DELETE /cart/items/:itemId - Remove item from cart
registry.registerPath({
  method: 'delete',
  path: '/cart/items/{itemId}',
  tags: ['Carts'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: cartItemParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.delete(
  '/items/:itemId',
  validateParams(cartItemParamsSchema),
  cartController.removeItem
);

// DELETE /cart - Clear entire cart
registry.registerPath({
  method: 'delete',
  path: '/cart',
  tags: ['Carts'],
  responses: { 200: { description: 'Success' } },
  security: [{ bearerAuth: [] }],
});
router.delete('/', cartController.clearCart);

export default router;
