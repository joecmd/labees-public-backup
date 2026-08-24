import { z } from 'zod';

// MongoDB ObjectId validation
const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId');

export const deleteFileParamsSchema = z
  .object({
    fileId: objectIdSchema,
  })
  .openapi('DeleteFileParamsRequest');

export type DeleteFileParamsRequest = z.infer<typeof deleteFileParamsSchema>;
