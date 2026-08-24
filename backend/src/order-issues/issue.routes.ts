import {
  authenticate,
  brandOwnerOrAdmin,
  validateBody,
  validateParams,
  validateQuery,
} from '@/middlewares';
import { Router } from 'express';
import { issueController } from './issue.controller';
import { OrderIssueValidations } from './issue.validations';
import { registry } from '@/lib/swagger';

const router = Router();
router.use(authenticate);

registry.registerPath({
  method: 'get',
  path: '/orders/{orderId}/issues',
  tags: ['Order-issues'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: OrderIssueValidations.orderIssuesParams,
    query: OrderIssueValidations.listIssuesQuery,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/:orderId/issues',
  validateParams(OrderIssueValidations.orderIssuesParams),
  validateQuery(OrderIssueValidations.listIssuesQuery),
  issueController.listOrderIssues.bind(issueController)
);

registry.registerPath({
  method: 'get',
  path: '/orders/{orderId}/issues/{issueId}',
  tags: ['Order-issues'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: OrderIssueValidations.issueDetailsParams,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/:orderId/issues/:issueId',
  validateParams(OrderIssueValidations.issueDetailsParams),
  issueController.getIssue.bind(issueController)
);

registry.registerPath({
  method: 'post',
  path: '/orders/{orderId}/issues/missing-item',
  tags: ['Order-issues'],
  responses: { 201: { description: 'Created' } },
  request: {
    params: OrderIssueValidations.orderIssuesParams,
    body: {
      content: {
        'application/json': { schema: OrderIssueValidations.missingItemIssue },
      },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/:orderId/issues/missing-item',
  validateParams(OrderIssueValidations.orderIssuesParams),
  validateBody(OrderIssueValidations.missingItemIssue),
  issueController.createMissingItemIssue.bind(issueController)
);

registry.registerPath({
  method: 'post',
  path: '/orders/{orderId}/issues/wrong-item',
  tags: ['Order-issues'],
  responses: { 201: { description: 'Created' } },
  request: {
    params: OrderIssueValidations.orderIssuesParams,
    body: {
      content: {
        'application/json': { schema: OrderIssueValidations.wrongItemIssue },
      },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/:orderId/issues/wrong-item',
  validateParams(OrderIssueValidations.orderIssuesParams),
  validateBody(OrderIssueValidations.wrongItemIssue),
  issueController.createWrongItemIssue.bind(issueController)
);

registry.registerPath({
  method: 'post',
  path: '/orders/{orderId}/issues/damaged-item',
  tags: ['Order-issues'],
  responses: { 201: { description: 'Created' } },
  request: {
    params: OrderIssueValidations.orderIssuesParams,
    body: {
      content: {
        'application/json': { schema: OrderIssueValidations.damagedItemIssue },
      },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/:orderId/issues/damaged-item',
  validateParams(OrderIssueValidations.orderIssuesParams),
  validateBody(OrderIssueValidations.damagedItemIssue),
  issueController.createDamagedItemIssue.bind(issueController)
);

registry.registerPath({
  method: 'post',
  path: '/orders/{orderId}/issues/late-order',
  tags: ['Order-issues'],
  responses: { 201: { description: 'Created' } },
  request: {
    params: OrderIssueValidations.orderIssuesParams,
    body: {
      content: {
        'application/json': { schema: OrderIssueValidations.lateOrderIssue },
      },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/:orderId/issues/late-order',
  validateParams(OrderIssueValidations.orderIssuesParams),
  validateBody(OrderIssueValidations.lateOrderIssue),
  issueController.createLateOrderIssue.bind(issueController)
);

registry.registerPath({
  method: 'post',
  path: '/orders/{orderId}/cancel',
  tags: ['Order-issues'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: OrderIssueValidations.orderIssuesParams,
    body: {
      content: {
        'application/json': {
          schema: OrderIssueValidations.requestCancellation,
        },
      },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/:orderId/cancel',
  validateParams(OrderIssueValidations.orderIssuesParams),
  validateBody(OrderIssueValidations.requestCancellation),
  issueController.requestOrderCancellation.bind(issueController)
);

registry.registerPath({
  method: 'patch',
  path: '/orders/{orderId}/issues/{issueId}/status',
  tags: ['Order-issues'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: OrderIssueValidations.issueDetailsParams,
    body: {
      content: {
        'application/json': { schema: OrderIssueValidations.updateIssueStatus },
      },
    },
  },
  security: [{ bearerAuth: [] }],
});
router.patch(
  '/:orderId/issues/:issueId/status',
  brandOwnerOrAdmin,
  validateParams(OrderIssueValidations.issueDetailsParams),
  validateBody(OrderIssueValidations.updateIssueStatus),
  issueController.updateIssueStatus.bind(issueController)
);

export default router;
