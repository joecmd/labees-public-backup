import { authenticate, validateBody } from '@/middlewares';
import { Router } from 'express';
import { checkoutController } from './checkout.controller';
import { checkoutQuoteSchema, checkoutSchema } from './checkout.validations';
import { registry } from '@/lib/swagger';

const router = Router();

// Checkout requires authentication
router.use(authenticate);

// POST /checkout - Process checkout for a specific brand
registry.registerPath({
  method: 'post',
  path: '/checkout',
  tags: ['Checkouts'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: { content: { 'application/json': { schema: checkoutSchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.post('/', validateBody(checkoutSchema), checkoutController.checkout);
router.post(
  '/quote',
  validateBody(checkoutQuoteSchema),
  checkoutController.quote
);

export default router;
