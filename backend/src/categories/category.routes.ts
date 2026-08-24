import { adminOnly, authenticate } from '@/middlewares/auth.middleware';
import { validateBody } from '@/middlewares/validation.middleware';
import { Router } from 'express';
import { categoryController } from './category.controller';
import {
  categoryListQuerySchema,
  categoryParamsSchema,
  categorySlugParamsSchema,
  createCategorySchema,
  updateCategorySchema,
} from './category.validations';
import { registry } from '@/lib/swagger';

const router = Router();

// Get all categories with pagination and filtering
registry.registerPath({
  method: 'get',
  path: '/categories',
  tags: ['Category'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: categoryListQuerySchema,
  },
});
router.get('/', categoryController.getAllCategories);

// Get category by ID
registry.registerPath({
  method: 'get',
  path: '/categories/{categoryId}',
  tags: ['Category'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: categoryParamsSchema,
  },
});
router.get('/:categoryId', categoryController.getCategoryById);

// Get category by slug
registry.registerPath({
  method: 'get',
  path: '/categories/slug/{slug}',
  tags: ['Category'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: categorySlugParamsSchema,
  },
});
router.get('/slug/:slug', categoryController.getCategoryBySlug);

router.use(authenticate);

registry.registerPath({
  method: 'post',
  path: '/categories',
  tags: ['Category'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: { content: { 'application/json': { schema: createCategorySchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/',
  adminOnly,
  validateBody(createCategorySchema),
  categoryController.createCategory
);

registry.registerPath({
  method: 'put',
  path: '/categories/{categoryId}',
  tags: ['Category'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: categoryParamsSchema,
    body: { content: { 'application/json': { schema: updateCategorySchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.put(
  '/:categoryId',
  adminOnly,
  validateBody(updateCategorySchema),
  categoryController.updateCategory
);

// Delete category (admin only)
registry.registerPath({
  method: 'delete',
  path: '/categories/{categoryId}',
  tags: ['Category'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: categoryParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.delete('/:categoryId', adminOnly, categoryController.deleteCategory);

export default router;
