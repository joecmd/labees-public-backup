import { adminOnly, authenticate } from '@/middlewares/auth.middleware';
import {
  validateBody,
  validateParams,
  validateQuery,
} from '@/middlewares/validation.middleware';
import { Router } from 'express';
import { adminHelpController } from './admin-help.controller';
import {
  addHelpTicketAgentMessageSchema,
  adminHelpTicketParamsSchema,
  adminHelpTicketsQuerySchema,
  assignHelpTicketAgentSchema,
  updateHelpTicketPrioritySchema,
  updateHelpTicketStatusSchema,
} from './admin-help.validations';
import { registry } from '@/lib/swagger';

const adminHelpRoutes = Router();

adminHelpRoutes.use(authenticate);
adminHelpRoutes.use(adminOnly);

registry.registerPath({
  method: 'get',
  path: '/admin/help/tickets',
  tags: ['Admin-help'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: adminHelpTicketsQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
adminHelpRoutes.get(
  '/tickets',
  validateQuery(adminHelpTicketsQuerySchema),
  adminHelpController.listTickets.bind(adminHelpController)
);

registry.registerPath({
  method: 'get',
  path: '/admin/help/tickets/{ticketId}',
  tags: ['Admin-help'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: adminHelpTicketParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
adminHelpRoutes.get(
  '/tickets/:ticketId',
  validateParams(adminHelpTicketParamsSchema),
  adminHelpController.getTicket.bind(adminHelpController)
);

registry.registerPath({
  method: 'patch',
  path: '/admin/help/tickets/{ticketId}/assign',
  tags: ['Admin-help'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: adminHelpTicketParamsSchema,
    body: {
      content: { 'application/json': { schema: assignHelpTicketAgentSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
adminHelpRoutes.patch(
  '/tickets/:ticketId/assign',
  validateParams(adminHelpTicketParamsSchema),
  validateBody(assignHelpTicketAgentSchema),
  adminHelpController.assignAgent.bind(adminHelpController)
);

registry.registerPath({
  method: 'patch',
  path: '/admin/help/tickets/{ticketId}/priority',
  tags: ['Admin-help'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: adminHelpTicketParamsSchema,
    body: {
      content: {
        'application/json': { schema: updateHelpTicketPrioritySchema },
      },
    },
  },
  security: [{ bearerAuth: [] }],
});
adminHelpRoutes.patch(
  '/tickets/:ticketId/priority',
  validateParams(adminHelpTicketParamsSchema),
  validateBody(updateHelpTicketPrioritySchema),
  adminHelpController.updatePriority.bind(adminHelpController)
);

registry.registerPath({
  method: 'patch',
  path: '/admin/help/tickets/{ticketId}/status',
  tags: ['Admin-help'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: adminHelpTicketParamsSchema,
    body: {
      content: { 'application/json': { schema: updateHelpTicketStatusSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
adminHelpRoutes.patch(
  '/tickets/:ticketId/status',
  validateParams(adminHelpTicketParamsSchema),
  validateBody(updateHelpTicketStatusSchema),
  adminHelpController.updateStatus.bind(adminHelpController)
);

registry.registerPath({
  method: 'post',
  path: '/admin/help/tickets/{ticketId}/messages',
  tags: ['Admin-help'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: adminHelpTicketParamsSchema,
    body: {
      content: {
        'application/json': { schema: addHelpTicketAgentMessageSchema },
      },
    },
  },
  security: [{ bearerAuth: [] }],
});
adminHelpRoutes.post(
  '/tickets/:ticketId/messages',
  validateParams(adminHelpTicketParamsSchema),
  validateBody(addHelpTicketAgentMessageSchema),
  adminHelpController.addMessage.bind(adminHelpController)
);

export default adminHelpRoutes;
