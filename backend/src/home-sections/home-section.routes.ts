import { registry } from '@/lib/swagger';
import { adminOnly, authenticate } from '@/middlewares/auth.middleware';
import {
  validateBody,
  validateParams,
  validateQuery,
} from '@/middlewares/validation.middleware';
import { Router } from 'express';
import { homeSectionController } from './home-section.controller';
import {
  createHomeSectionEntrySchema,
  homeSectionAdminListQuerySchema,
  homeSectionEntryParamsSchema,
  reorderHomeSectionEntriesSchema,
  toggleHomeSectionEntrySchema,
  updateHomeSectionEntrySchema,
} from './home-section.validations';

const router = Router();

registry.registerPath({
  method: 'get',
  path: '/home-sections',
  tags: ['Home Sections'],
  responses: { 200: { description: 'Active curated home sections' } },
});
router.get('/', homeSectionController.getActiveSections);

router.use(authenticate, adminOnly);

registry.registerPath({
  method: 'get',
  path: '/home-sections/admin',
  tags: ['Home Sections'],
  responses: { 200: { description: 'Paginated home section entries' } },
});
router.get(
  '/admin',
  validateQuery(homeSectionAdminListQuerySchema),
  homeSectionController.getAdminEntries
);

registry.registerPath({
  method: 'post',
  path: '/home-sections/admin',
  tags: ['Home Sections'],
  request: {
    body: {
      content: {
        'application/json': { schema: createHomeSectionEntrySchema },
      },
    },
  },
  responses: { 201: { description: 'Home section entry created' } },
});
router.post(
  '/admin',
  validateBody(createHomeSectionEntrySchema),
  homeSectionController.createEntry
);

registry.registerPath({
  method: 'put',
  path: '/home-sections/admin/reorder',
  tags: ['Home Sections'],
  request: {
    body: {
      content: {
        'application/json': { schema: reorderHomeSectionEntriesSchema },
      },
    },
  },
  responses: { 200: { description: 'Home section entries reordered' } },
});
router.put(
  '/admin/reorder',
  validateBody(reorderHomeSectionEntriesSchema),
  homeSectionController.reorderEntries
);

registry.registerPath({
  method: 'get',
  path: '/home-sections/admin/{entryId}',
  tags: ['Home Sections'],
  responses: { 200: { description: 'Home section entry' } },
});
router.get(
  '/admin/:entryId',
  validateParams(homeSectionEntryParamsSchema),
  homeSectionController.getEntry
);

registry.registerPath({
  method: 'put',
  path: '/home-sections/admin/{entryId}',
  tags: ['Home Sections'],
  request: {
    body: {
      content: {
        'application/json': { schema: updateHomeSectionEntrySchema },
      },
    },
  },
  responses: { 200: { description: 'Home section entry updated' } },
});
router.put(
  '/admin/:entryId',
  validateParams(homeSectionEntryParamsSchema),
  validateBody(updateHomeSectionEntrySchema),
  homeSectionController.updateEntry
);

registry.registerPath({
  method: 'patch',
  path: '/home-sections/admin/{entryId}/toggle',
  tags: ['Home Sections'],
  request: {
    body: {
      content: {
        'application/json': { schema: toggleHomeSectionEntrySchema },
      },
    },
  },
  responses: { 200: { description: 'Home section entry toggled' } },
});
router.patch(
  '/admin/:entryId/toggle',
  validateParams(homeSectionEntryParamsSchema),
  validateBody(toggleHomeSectionEntrySchema),
  homeSectionController.setEntryActive
);

registry.registerPath({
  method: 'delete',
  path: '/home-sections/admin/{entryId}',
  tags: ['Home Sections'],
  responses: { 200: { description: 'Home section entry deleted' } },
});
router.delete(
  '/admin/:entryId',
  validateParams(homeSectionEntryParamsSchema),
  homeSectionController.deleteEntry
);

export default router;
