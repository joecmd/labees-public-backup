import {
  authenticate,
  brandMemberOrOwner,
} from '@/middlewares/auth.middleware';
import {
  validateBody,
  validateParams,
} from '@/middlewares/validation.middleware';
import { Router } from 'express';
import { labelController } from './label.controller';
import {
  createLabelSchema,
  labelParamsSchema,
  updateLabelSchema,
} from './label.validations';

const router = Router();

// Vendor routes — brand owner or member.
router.use(authenticate, brandMemberOrOwner);

router.get('/mine', labelController.listMine.bind(labelController));

router.post(
  '/',
  validateBody(createLabelSchema),
  labelController.create.bind(labelController)
);

router.put(
  '/:labelId',
  validateParams(labelParamsSchema),
  validateBody(updateLabelSchema),
  labelController.update.bind(labelController)
);

router.delete(
  '/:labelId',
  validateParams(labelParamsSchema),
  labelController.remove.bind(labelController)
);

export default router;
