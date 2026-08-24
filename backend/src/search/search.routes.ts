import { Router } from 'express';
import { z } from 'zod';
import { searchController } from './search.controller';
import { registry } from '@/lib/swagger';

const router = Router();

const searchQuerySchema = z
  .object({
    q: z.string().optional(),
    limit: z
      .string()
      .regex(/^\d+$/, 'Limit must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0 && val <= 50, 'Limit must be between 1 and 50')
      .optional(),
    localized: z
      .string()
      .regex(/^(true|false)$/)
      .optional(),
  })
  .openapi('SearchQueryRequest');

// Public unified search endpoint
registry.registerPath({
  method: 'get',
  path: '/search',
  tags: ['Searches'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: searchQuerySchema,
  },
});
router.get('/', searchController.search);

export default router;
