import { authenticate } from '@/middlewares/auth.middleware';
import {
  validateBody,
  validateParams,
} from '@/middlewares/validation.middleware';
import { Router } from 'express';
import { addressController } from './address.controller';
import {
  addressParamsSchema,
  createAddressSchema,
  updateAddressSchema,
} from './address.validations';
import { registry } from '@/lib/swagger';

const router = Router();

// All address routes require authentication
router.use(authenticate);

// Get all user addresses
registry.registerPath({
  method: 'get',
  path: '/addresses',
  tags: ['Address'],
  responses: { 200: { description: 'Success' } },
  security: [{ bearerAuth: [] }],
});
router.get('/', addressController.getAddresses);

// Get single address
registry.registerPath({
  method: 'get',
  path: '/addresses/{addressId}',
  tags: ['Address'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: addressParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.get(
  '/:addressId',
  validateParams(addressParamsSchema),
  addressController.getAddress
);

// Create address
registry.registerPath({
  method: 'post',
  path: '/addresses',
  tags: ['Address'],
  responses: { 201: { description: 'Address created' } },
  request: {
    body: { content: { 'application/json': { schema: createAddressSchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.post(
  '/',
  validateBody(createAddressSchema),
  addressController.createAddress
);

// Update address
registry.registerPath({
  method: 'put',
  path: '/addresses/{addressId}',
  tags: ['Address'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: addressParamsSchema,
    body: { content: { 'application/json': { schema: updateAddressSchema } } },
  },
  security: [{ bearerAuth: [] }],
});
router.put(
  '/:addressId',
  validateParams(addressParamsSchema),
  validateBody(updateAddressSchema),
  addressController.updateAddress
);

// Delete address
registry.registerPath({
  method: 'delete',
  path: '/addresses/{addressId}',
  tags: ['Address'],
  responses: { 200: { description: 'Success' } },
  request: {
    params: addressParamsSchema,
  },
  security: [{ bearerAuth: [] }],
});
router.delete(
  '/:addressId',
  validateParams(addressParamsSchema),
  addressController.deleteAddress
);

export default router;
