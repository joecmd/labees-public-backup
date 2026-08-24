import { IssueStatus, IssueType } from '@/shared/constants/issues';
import { z } from 'zod';

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

const HELP_SOURCES = ['web', 'mobile', 'phone', 'email', 'chat'] as const;

export const helpTicketParamsSchema = z
  .object({
    ticketId: objectIdSchema,
  })
  .openapi('HelpTicketParamsRequest');

export const helpTicketsQuerySchema = z
  .object({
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
    status: z.enum(Object.values(IssueStatus)).optional(),
    type: z.enum(Object.values(IssueType)).optional(),
  })
  .openapi('HelpTicketsQueryRequest');

export const createHelpTicketSchema = z
  .object({
    type: z.enum(Object.values(IssueType)),
    subject: z
      .string()
      .trim()
      .min(3, 'Subject must be at least 3 characters')
      .max(200, 'Subject cannot exceed 200 characters'),
    description: z
      .string()
      .trim()
      .min(10, 'Description must be at least 10 characters')
      .max(2000, 'Description cannot exceed 2000 characters'),
    relatedOrderId: objectIdSchema.optional(),
    relatedProductId: objectIdSchema.optional(),
    attachmentFileIds: z
      .array(objectIdSchema)
      .max(5, 'Maximum 5 attachments allowed')
      .optional(),
    tags: z
      .array(z.string().trim().min(1).max(30))
      .max(10, 'Maximum 10 tags allowed')
      .optional(),
    source: z.enum(HELP_SOURCES).optional(),
  })
  .openapi('CreateHelpTicketRequest');

export const addHelpTicketMessageSchema = z
  .object({
    message: z
      .string()
      .trim()
      .min(1, 'Message cannot be empty')
      .max(2000, 'Message cannot exceed 2000 characters'),
    attachmentFileIds: z
      .array(objectIdSchema)
      .max(5, 'Maximum 5 attachments allowed')
      .optional(),
  })
  .openapi('AddHelpTicketMessageRequest');
