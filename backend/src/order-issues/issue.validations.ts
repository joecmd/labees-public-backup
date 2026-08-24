import { z } from 'zod';

const RESOLUTION_TYPES = ['exchange', 'refund'] as const;

const CANCELLATION_REASONS = [
  'changed_mind',
  'found_better_price',
  'ordered_by_mistake',
  'delivery_too_long',
  'other',
] as const;

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

const notesSchema = z
  .string()
  .trim()
  .max(2000, 'Notes must not exceed 2000 characters')
  .optional();

const orderItemIndexSchema = z
  .number({ message: 'orderItemIndex is required' })
  .int('orderItemIndex must be an integer')
  .nonnegative('orderItemIndex must be 0 or greater');

const fileIdsRequiredSchema = z
  .array(objectIdSchema)
  .min(1, 'At least one fileId is required')
  .max(5, 'Maximum 5 files allowed');

const fileIdsOptionalSchema = z
  .array(objectIdSchema)
  .max(5, 'Maximum 5 files allowed')
  .optional();

export class OrderIssueValidations {
  static readonly missingItemIssue = z
    .object({
      orderItemIndex: orderItemIndexSchema,
      notes: notesSchema,
      fileIds: fileIdsOptionalSchema,
    })
    .openapi('CreateMissingItemIssueRequest');

  static readonly wrongItemIssue = z
    .object({
      orderItemIndex: orderItemIndexSchema,
      resolution: z.enum(RESOLUTION_TYPES, {
        error: `resolution must be one of: ${RESOLUTION_TYPES.join(', ')}`,
      }),
      fileIds: fileIdsRequiredSchema,
      notes: notesSchema,
    })
    .openapi('CreateWrongItemIssueRequest');

  static readonly damagedItemIssue = z
    .object({
      orderItemIndex: orderItemIndexSchema,
      fileIds: fileIdsRequiredSchema,
      notes: notesSchema,
    })
    .openapi('CreateDamagedItemIssueRequest');

  static readonly lateOrderIssue = z
    .object({
      notes: notesSchema,
    })
    .openapi('CreateLateOrderIssueRequest');

  static readonly orderIssuesParams = z.object({
    orderId: objectIdSchema,
  });

  static readonly issueDetailsParams = z.object({
    orderId: objectIdSchema,
    issueId: objectIdSchema,
  });

  static readonly listIssuesQuery = z.object({
    page: z
      .string()
      .regex(/^\d+$/, 'Page must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0, 'Page must be greater than 0')
      .optional(),
    limit: z
      .string()
      .regex(/^\d+$/, 'Limit must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0 && val <= 100, 'Limit must be between 1 and 100')
      .optional(),
  });

  static readonly requestCancellation = z.object({
    reason: z.enum(CANCELLATION_REASONS),
    comments: z.string().trim().max(500).optional(),
  });

  static readonly updateIssueStatus = z
    .object({
      status: z.enum(['under_review', 'resolved', 'rejected'], {
        error: 'Status must be one of: under_review, resolved, rejected',
      }),
      adminNote: z.string().trim().max(500).optional(),
    })
    .superRefine((value, context) => {
      if (
        (value.status === 'resolved' || value.status === 'rejected') &&
        !value.adminNote
      ) {
        context.addIssue({
          code: 'custom',
          path: ['adminNote'],
          message: 'An internal decision note is required',
        });
      }
    });

  static readonly VALID_STATUS_TRANSITIONS: Record<string, string[]> = {
    submitted: ['under_review', 'rejected'],
    under_review: ['resolved', 'rejected'],
    resolved: [],
    rejected: [],
  };
}

export type CreateMissingItemInput = z.infer<
  typeof OrderIssueValidations.missingItemIssue
>;
export type CreateWrongItemInput = z.infer<
  typeof OrderIssueValidations.wrongItemIssue
>;
export type CreateDamagedItemInput = z.infer<
  typeof OrderIssueValidations.damagedItemIssue
>;
export type CreateLateOrderInput = z.infer<
  typeof OrderIssueValidations.lateOrderIssue
>;

export type UpdateIssueStatusInput = z.infer<
  typeof OrderIssueValidations.updateIssueStatus
>;
