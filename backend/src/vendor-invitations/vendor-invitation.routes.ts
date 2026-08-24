import { adminOnly, authenticate } from '@/middlewares/auth.middleware';
import {
  validateBody,
  validateParams,
} from '@/middlewares/validation.middleware';
import { Router } from 'express';
import { vendorInvitationController } from './vendor-invitation.controller';
import {
  claimVendorInvitationSchema,
  createVendorInvitationSchema,
  vendorInvitationIdParamsSchema,
  vendorInvitationTokenParamsSchema,
} from './vendor-invitation.validations';

export const vendorInvitationAdminRoutes = Router();
vendorInvitationAdminRoutes.use(authenticate, adminOnly);
vendorInvitationAdminRoutes.get(
  '/',
  vendorInvitationController.list.bind(vendorInvitationController)
);
vendorInvitationAdminRoutes.post(
  '/',
  validateBody(createVendorInvitationSchema),
  vendorInvitationController.create.bind(vendorInvitationController)
);
vendorInvitationAdminRoutes.delete(
  '/:invitationId',
  validateParams(vendorInvitationIdParamsSchema),
  vendorInvitationController.revoke.bind(vendorInvitationController)
);

export const vendorInvitationPublicRoutes = Router();
vendorInvitationPublicRoutes.get(
  '/:token',
  validateParams(vendorInvitationTokenParamsSchema),
  vendorInvitationController.getPublic.bind(vendorInvitationController)
);
vendorInvitationPublicRoutes.post(
  '/:token/claim',
  validateParams(vendorInvitationTokenParamsSchema),
  validateBody(claimVendorInvitationSchema),
  vendorInvitationController.claim.bind(vendorInvitationController)
);
