import {
  authenticate,
  validateBody,
  validateParams,
  validateQuery,
} from '@/middlewares';
import { Router } from 'express';
import { helpController } from './help.controller';
import {
  addHelpTicketMessageSchema,
  createHelpTicketSchema,
  helpTicketParamsSchema,
  helpTicketsQuerySchema,
} from './help.validations';
import { registry } from '@/lib/swagger';

const helpRoutes = Router();

registry.registerPath({
  method: 'get',
  path: '/help/contact-info',
  tags: ['Help'],
  responses: { 200: { description: 'Success' } },
});
helpRoutes.get(
  '/contact-info',
  helpController.getContactInfo.bind(helpController)
);

helpRoutes.use(authenticate);

registry.registerPath({
  method: 'get',
  path: '/help/tickets',
  tags: ['Help'],
  responses: { 200: { description: 'Success' } },
  request: {
    query: helpTicketsQuerySchema,
  },
  security: [{ bearerAuth: [] }],
});
helpRoutes.get(
  '/tickets',
  validateQuery(helpTicketsQuerySchema),
  helpController.listTickets.bind(helpController)
);

registry.registerPath({
  method: 'get',
  path: '/help/tickets/{ticketId}',
  tags: ['Help'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: helpTicketParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
helpRoutes.get(
  '/tickets/:ticketId',
  validateParams(helpTicketParamsSchema),
  helpController.getTicket.bind(helpController)
);

registry.registerPath({
  method: 'post',
  path: '/help/tickets',
  tags: ['Help'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: {
      content: { 'application/json': { schema: createHelpTicketSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
helpRoutes.post(
  '/tickets',
  validateBody(createHelpTicketSchema),
  helpController.createTicket.bind(helpController)
);

registry.registerPath({
  method: 'post',
  path: '/help/tickets/{ticketId}/messages',
  tags: ['Help'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: helpTicketParamsSchema,
    body: {
      content: { 'application/json': { schema: addHelpTicketMessageSchema } },
    },
  },
  security: [{ bearerAuth: [] }],
});
helpRoutes.post(
  '/tickets/:ticketId/messages',
  validateParams(helpTicketParamsSchema),
  validateBody(addHelpTicketMessageSchema),
  helpController.addMessage.bind(helpController)
);

export default helpRoutes;
