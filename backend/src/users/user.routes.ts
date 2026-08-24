import { authenticate } from '@/middlewares/auth.middleware';
import { validateBody } from '@/middlewares/validation.middleware';
import { Router } from 'express';
import userSocialRoutes from '../user-social/user-social.routes';
import { userController } from './user.controller';
import { updateUserInfoSchema } from './user.validations';
import { registry } from '@/lib/swagger';

const userRoutes = Router();

// All user routes require authentication
userRoutes.use(authenticate);

// Protected routes
registry.registerPath({
  method: 'get',
  path: '/users/profile',
  tags: ['Users'],
  responses: { 200: { description: 'Success' } },
});
userRoutes.get('/profile', userController.getUserProfile);
registry.registerPath({
  method: 'put',
  path: '/users/profile',
  tags: ['Users'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: { content: { 'application/json': { schema: updateUserInfoSchema } } },
  },
});
userRoutes.put(
  '/profile',
  validateBody(updateUserInfoSchema),
  userController.updateUserInfo
);

registry.registerPath({
  method: 'patch',
  path: '/users/profile',
  tags: ['Users'],
  responses: { 200: { description: 'Success' } },
  request: {
    body: { content: { 'application/json': { schema: updateUserInfoSchema } } },
  },
});
userRoutes.patch(
  '/profile',
  validateBody(updateUserInfoSchema),
  userController.updateUserInfo
);

userRoutes.use('/', userSocialRoutes);

export default userRoutes;
