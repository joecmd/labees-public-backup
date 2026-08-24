import {
  IssuePriority,
  IssueResolution,
  IssueStatus,
  IssueType,
} from '@/shared/constants/issues';
import { z } from 'zod';

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

const nullableObjectIdSchema = z.union([objectIdSchema, z.null()]);

export const adminHelpTicketParamsSchema = z
  .object({
    ticketId: objectIdSchema,
  })
  .openapi('AdminHelpTicketParamsRequest');

export const adminHelpTicketsQuerySchema = z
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
    priority: z.enum(Object.values(IssuePriority)).optional(),
    type: z.enum(Object.values(IssueType)).optional(),
    customerId: objectIdSchema.optional(),
    assignedAgentId: objectIdSchema.optional(),
    overdue: z
      .string()
      .regex(/^(true|false)$/)
      .transform(val => val === 'true')
      .optional(),
    unassigned: z
      .string()
      .regex(/^(true|false)$/)
      .transform(val => val === 'true')
      .optional(),
  })
  .openapi('AdminHelpTicketsQueryRequest');

export const assignHelpTicketAgentSchema = z
  .object({
    agentId: nullableObjectIdSchema,
  })
  .openapi('AssignHelpTicketAgentRequest');

export const updateHelpTicketPrioritySchema = z
  .object({
    priority: z.enum(Object.values(IssuePriority)),
  })
  .openapi('UpdateHelpTicketPriorityRequest');

export const updateHelpTicketStatusSchema = z
  .object({
    status: z.enum(Object.values(IssueStatus)),
    resolution: z.enum(Object.values(IssueResolution)).optional(),
    resolutionNotes: z.string().trim().min(1).max(1000).optional(),
    escalationReason: z.string().trim().min(1).max(500).optional(),
    escalatedTo: objectIdSchema.optional(),
  })
  .superRefine((data, ctx) => {
    if (
      (data.status === IssueStatus.RESOLVED ||
        data.status === IssueStatus.CLOSED) &&
      !data.resolution
    ) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        path: ['resolution'],
        message: 'resolution is required when closing or resolving a ticket',
      });
    }

    if (data.status === IssueStatus.ESCALATED && !data.escalationReason) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        path: ['escalationReason'],
        message: 'escalationReason is required when status is escalated',
      });
    }
  })
  .openapi('UpdateHelpTicketStatusRequest');

export const addHelpTicketAgentMessageSchema = z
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
  .openapi('AddHelpTicketAgentMessageRequest');
