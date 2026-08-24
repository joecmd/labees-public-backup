import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import { Request, Response } from 'express';
import { UpdateUserInfoRequest } from './user.models';
import { userService } from './user.service';

class UserController {
  async getUserProfile(req: AuthenticatedRequest, res: Response) {
    try {
      // Get user ID from authenticated request
      if (!req.user?.id) {
        return res.status(401).json({
          success: false,
          message: 'User not authenticated',
        });
      }

      const result = await userService.getUserProfile(req.user.id);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, message: errorMessage });
    }
  }

  async updateUserInfo(
    req: Request<object, object, UpdateUserInfoRequest> & AuthenticatedRequest,
    res: Response
  ) {
    try {
      // Get user ID from authenticated request
      if (!req.user?.id) {
        return res.status(401).json({
          success: false,
          message: 'User not authenticated',
        });
      }

      const result = await userService.updateUserInfo(req.user.id, req.body);
      res.status(200).json({
        success: true,
        data: result,
        message: 'User information updated successfully',
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, message: errorMessage });
    }
  }
}

export const userController = new UserController();
