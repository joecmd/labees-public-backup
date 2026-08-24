import { adminOnly, authenticate } from '@/middlewares/auth.middleware';
import {
  validateBody,
  validateParams,
} from '@/middlewares/validation.middleware';
import { Router } from 'express';
import { vendorApplicationController } from './vendor-application.controller';
import {
  reviewVendorApplicationSchema,
  submitVendorApplicationSchema,
  vendorApplicationParamsSchema,
} from './vendor-application.validations';

export const vendorApplicationPublicRoutes = Router();
vendorApplicationPublicRoutes.post(
  '/',
  validateBody(submitVendorApplicationSchema),
  vendorApplicationController.submit.bind(vendorApplicationController)
);

export const vendorApplicationAdminRoutes = Router();
vendorApplicationAdminRoutes.use(authenticate, adminOnly);
vendorApplicationAdminRoutes.get(
  '/',
  vendorApplicationController.list.bind(vendorApplicationController)
);
vendorApplicationAdminRoutes.post(
  '/:applicationId/approve',
  validateParams(vendorApplicationParamsSchema),
  vendorApplicationController.approve.bind(vendorApplicationController)
);
vendorApplicationAdminRoutes.post(
  '/:applicationId/reject',
  validateParams(vendorApplicationParamsSchema),
  validateBody(reviewVendorApplicationSchema),
  vendorApplicationController.reject.bind(vendorApplicationController)
);
