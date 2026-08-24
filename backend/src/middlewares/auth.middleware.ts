import { tokenService } from '@/auth/token.service';
import { UserModel } from '@/entities/user.entity';
import { UserRoles } from '@/shared/constants/user';
import { NextFunction, Request, Response } from 'express';

// Extend Request interface to include user
export interface AuthenticatedRequest extends Request {
  user?: {
    id: string;
    email: string;
    fullName: string;
    role: string;
    gender: string;
  };
}

/**
 * Authentication middleware - verifies JWT token
 */
export const authenticate = async (
  req: AuthenticatedRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({
        success: false,
        error: 'Access token is required',
      });
    }

    const token = authHeader.substring(7); // Remove 'Bearer ' prefix
    const validation = tokenService.validateToken(token);

    if (!validation.valid) {
      return res.status(401).json({
        success: false,
        error: validation.error || 'Invalid token',
      });
    }

    // Get full user data including role
    const user = await UserModel.findById(validation.payload?.id).select(
      '-password'
    );
    if (!user) {
      return res.status(401).json({
        success: false,
        error: 'User not found',
      });
    }

    if (user.isSuspended) {
      return res.status(403).json({
        success: false,
        error: 'This account is suspended',
      });
    }

    req.user = {
      id: user.id,
      email: user.email,
      fullName: user.fullName,
      role: user.role,
      gender: user.gender,
    };

    next();
  } catch {
    return res.status(401).json({
      success: false,
      error: 'Authentication failed',
    });
  }
};

/**
 * Authorization middleware factory - checks user roles
 */
export const authorize = (allowedRoles: string[]) => {
  return (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
    if (!req.user) {
      return res.status(401).json({
        success: false,
        error: 'Authentication required',
      });
    }

    if (!allowedRoles.includes(req.user.role)) {
      return res.status(403).json({
        success: false,
        error: 'Insufficient permissions',
      });
    }

    next();
  };
};

/**
 * Admin only middleware
 */
export const adminOnly = authorize([UserRoles.ADMIN, UserRoles.SUPER_ADMIN]);

/**
 * Brand owner only middleware
 */
export const brandOwnerOnly = authorize([UserRoles.BRAND_OWNER]);

/**
 * Brand owner or admin middleware
 */
export const brandOwnerOrAdmin = authorize([
  UserRoles.BRAND_OWNER,
  UserRoles.ADMIN,
  UserRoles.SUPER_ADMIN,
]);

/**
 * Brand member or owner middleware
 */
export const brandMemberOrOwner = authorize([
  UserRoles.BRAND_OWNER,
  UserRoles.BRAND_MEMBER,
  UserRoles.ADMIN,
  UserRoles.SUPER_ADMIN,
]);
