import { z } from 'zod';

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

export const createLabelSchema = z
  .object({
    name: z.string().min(1, 'name is required').max(60),
  })
  .openapi('CreateLabelRequest');

export const updateLabelSchema = z
  .object({
    name: z.string().min(1).max(60).optional(),
  })
  .openapi('UpdateLabelRequest');

export const labelParamsSchema = z
  .object({ labelId: objectIdSchema })
  .openapi('LabelParamsRequest');
