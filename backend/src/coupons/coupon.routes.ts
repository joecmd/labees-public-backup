import {
  authenticate,
  brandMemberOrOwner,
} from '@/middlewares/auth.middleware';
import {
  validateBody,
  validateParams,
} from '@/middlewares/validation.middleware';
import { Router } from 'express';
import { couponController } from './coupon.controller';
import {
  couponParamsSchema,
  createCouponSchema,
  updateCouponSchema,
  validateCouponSchema,
} from './coupon.validations';

const router = Router();

// Customer-facing: validate a coupon against a cart (any authenticated user).
router.post(
  '/validate',
  authenticate,
  validateBody(validateCouponSchema),
  couponController.validate.bind(couponController)
);

// Vendor routes — brand owner or member.
router.use(authenticate, brandMemberOrOwner);

router.get('/mine', couponController.listMine.bind(couponController));

router.post(
  '/',
  validateBody(createCouponSchema),
  couponController.create.bind(couponController)
);

router.put(
  '/:couponId',
  validateParams(couponParamsSchema),
  validateBody(updateCouponSchema),
  couponController.update.bind(couponController)
);

router.delete(
  '/:couponId',
  validateParams(couponParamsSchema),
  couponController.remove.bind(couponController)
);

export default router;
