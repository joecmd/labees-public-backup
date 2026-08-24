import { registry } from '@/lib/swagger';
import { Router } from 'express';
import { z } from 'zod';
import { geocodingController } from './geocoding.controller';

const router = Router();

const searchQuerySchema = z
  .object({
    q: z.string().optional(),
    limit: z
      .string()
      .regex(/^\d+$/, 'Limit must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0 && val <= 10, 'Limit must be between 1 and 10')
      .optional(),
  })
  .openapi('GeocodingSearchRequest');

const reverseQuerySchema = z
  .object({
    lat: z.string(),
    lng: z.string(),
  })
  .openapi('GeocodingReverseRequest');

// Public: address autocomplete for the location pickers (proxied to the
// geocoding provider so no key is exposed and the provider is swappable).
registry.registerPath({
  method: 'get',
  path: '/geocoding/search',
  tags: ['Geocoding'],
  responses: { 200: { description: 'Success' } },
  request: { query: searchQuerySchema },
});
router.get('/search', geocodingController.search);

// Public: reverse-geocode coordinates → readable address string.
registry.registerPath({
  method: 'get',
  path: '/geocoding/reverse',
  tags: ['Geocoding'],
  responses: { 200: { description: 'Success' } },
  request: { query: reverseQuerySchema },
});
router.get('/reverse', geocodingController.reverse);

export default router;
