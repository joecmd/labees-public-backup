import { FashionInteractionTypes } from '@/entities/fashion-interaction.entity';
import { z } from 'zod';

const objectId = z.string().regex(/^[0-9a-fA-F]{24}$/, 'Invalid object id');

export const fashionInteractionSchema = z
  .object({
    eventType: z.enum(FashionInteractionTypes),
    productId: objectId.optional(),
    brandId: objectId.optional(),
    categoryId: objectId.optional(),
    orderId: objectId.optional(),
    tags: z.array(z.string().trim().min(1).max(60)).max(30).optional(),
    selectedColor: z.string().trim().min(1).max(80).optional(),
    selectedSize: z.string().trim().min(1).max(80).optional(),
    query: z.string().trim().min(1).max(200).optional(),
    sourceSurface: z.string().trim().min(1).max(80).optional(),
    locale: z.string().trim().min(2).max(16).optional(),
    sessionId: z.string().trim().min(1).max(100).optional(),
    resultPosition: z.number().int().min(0).max(10000).optional(),
    dwellTimeMs: z.number().int().min(0).max(86400000).optional(),
    occurredAt: z.iso.datetime().optional(),
  })
  .strict()
  .openapi('FashionInteractionEvent');

export const fashionInteractionBatchSchema = z
  .object({
    events: z.array(fashionInteractionSchema).min(1).max(50),
  })
  .strict()
  .openapi('FashionInteractionBatch');

export type FashionInteractionRequest = z.infer<
  typeof fashionInteractionSchema
>;
