import { registry } from '@/lib/swagger';
import { authenticate, validateBody } from '@/middlewares';
import { Router } from 'express';
import { fashionInteractionController } from './fashion-interaction.controller';
import {
  fashionInteractionBatchSchema,
  fashionInteractionSchema,
} from './fashion-interaction.validations';

const router = Router();
router.use(authenticate);

registry.registerPath({
  method: 'post',
  path: '/fashion-interactions',
  tags: ['Fashion Interactions'],
  request: {
    body: {
      content: { 'application/json': { schema: fashionInteractionSchema } },
    },
  },
  responses: { 202: { description: 'Event accepted' } },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/',
  validateBody(fashionInteractionSchema),
  fashionInteractionController.record.bind(fashionInteractionController)
);

registry.registerPath({
  method: 'post',
  path: '/fashion-interactions/batch',
  tags: ['Fashion Interactions'],
  request: {
    body: {
      content: {
        'application/json': { schema: fashionInteractionBatchSchema },
      },
    },
  },
  responses: { 202: { description: 'Events accepted' } },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/batch',
  validateBody(fashionInteractionBatchSchema),
  fashionInteractionController.recordBatch.bind(fashionInteractionController)
);

export default router;
