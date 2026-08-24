import { adminOnly, authenticate } from '@/middlewares/auth.middleware';
import {
  validateBody,
  validateParams,
  validateQuery,
} from '@/middlewares/validation.middleware';
import { Router } from 'express';
import { settlementController } from './settlement.controller';
import {
  bankDetailsSchema,
  commissionSchema,
  markPaidSchema,
  settlementBrandParamsSchema,
  settlementListQuerySchema,
} from './settlement.validations';

const router = Router();
router.use(authenticate, adminOnly);
router.get('/', validateQuery(settlementListQuerySchema), settlementController.list);
router.patch(
  '/brands/:brandId/bank',
  validateParams(settlementBrandParamsSchema),
  validateBody(bankDetailsSchema),
  settlementController.updateBank
);
router.patch(
  '/brands/:brandId/commission',
  validateParams(settlementBrandParamsSchema),
  validateBody(commissionSchema),
  settlementController.updateCommission
);
router.post(
  '/brands/:brandId/pay',
  validateParams(settlementBrandParamsSchema),
  validateBody(markPaidSchema),
  settlementController.markPaid
);

export default router;
