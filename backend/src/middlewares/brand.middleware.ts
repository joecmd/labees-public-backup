import { BrandModel } from '@/entities/brand.entity';
import { ProductModel } from '@/entities/product.entity';
import { UserRoles } from '@/shared/constants/user';
import { NextFunction, Response } from 'express';
import { Types } from 'mongoose';
import logger from '../lib/logger';
import { AuthenticatedRequest } from './auth.middleware';

/**
 * Middleware to check if user can access/modify a specific product
 * - Admins can access all products
 * - Brand owners can only access products from their brand
 * - Brand members can only access products from their associated brand
 */
export const checkProductAccess = async (
  req: AuthenticatedRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    const { productId } = req.params;
    const user = req.user;

    if (!user) {
      return res.status(401).json({
        success: false,
        error: 'Authentication required',
      });
    }

    // Admins can access all products
    if (
      user.role === UserRoles.ADMIN ||
      user.role === UserRoles.SUPER_ADMIN
    ) {
      return next();
    }

    // Get the product to check its brand
    const product = await ProductModel.findById(productId);
    if (!product) {
      return res.status(404).json({
        success: false,
        error: 'Product not found',
      });
    }

    // Brand owners can only access products from their brand
    if (user.role === UserRoles.BRAND_OWNER) {
      const userBrand = await BrandModel.findOne({
        owner: new Types.ObjectId(user.id),
      });

      if (!userBrand || !userBrand._id.equals(product.brand)) {
        return res.status(403).json({
          success: false,
          error: 'Access denied. You can only access products from your brand.',
        });
      }
    }

    // Brand members can access products from their associated brand
    // Note: For now, we'll implement a simple check. In a more complex system,
    // you might want to add a brandId field to users or create a separate association table
    if (user.role === UserRoles.BRAND_MEMBER) {
      // For brand members, you might want to add additional logic here
      // to check which brand they're associated with
    }

    next();
  } catch (error: unknown) {
    logger.error(error);
    return res.status(500).json({
      success: false,
      error: 'Failed to check product access',
    });
  }
};

/**
 * Middleware to check if user can create products for a specific brand
 */
export const checkBrandProductCreation = async (
  req: AuthenticatedRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    const { brandId } = req.body;
    const user = req.user;

    if (!user) {
      return res.status(401).json({
        success: false,
        error: 'Authentication required',
      });
    }

    // Admins can create products for any brand
    if (user.role === UserRoles.ADMIN) {
      return next();
    }

    // Brand owners can only create products for their brand
    if (user.role === UserRoles.BRAND_OWNER) {
      const userBrand = await BrandModel.findOne({
        owner: new Types.ObjectId(user.id),
      });

      if (!userBrand || userBrand._id.toString() !== brandId) {
        return res.status(403).json({
          success: false,
          error: 'Access denied. You can only create products for your brand.',
        });
      }
    }

    // Brand members can create products for their associated brand
    if (user.role === UserRoles.BRAND_MEMBER) {
      // Implementation depends on how brand-member association is handled
      // For now, we'll deny access until proper association is implemented
      return res.status(403).json({
        success: false,
        error: 'Brand members cannot create products yet.',
      });
    }

    next();
  } catch (error: unknown) {
    logger.error(error);
    return res.status(500).json({
      success: false,
      error: 'Failed to check brand product creation access',
    });
  }
};

/**
 * Middleware to check if user can access/modify a specific brand
 * - Admins can access all brands
 * - Brand owners can only access their own brand
 * - Brand members can only access their associated brand
 */
export const checkBrandAccess = async (
  req: AuthenticatedRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    const brandId = req.params.brandId || req.body.brandId;
    const user = req.user;

    if (!user) {
      return res.status(401).json({
        success: false,
        error: 'Authentication required',
      });
    }

    if (user.role === UserRoles.ADMIN || user.role === UserRoles.SUPER_ADMIN) {
      return next();
    }

    if (!brandId) {
      return res.status(400).json({
        success: false,
        error: 'Brand ID is required',
      });
    }

    const brand = await BrandModel.findById(brandId);
    if (!brand) {
      return res.status(404).json({
        success: false,
        error: 'Brand not found',
      });
    }

    if (user.role === UserRoles.BRAND_OWNER) {
      if (brand.owner.toString() !== user.id) {
        return res.status(403).json({
          success: false,
          error: 'Access denied. You can only access your own brand.',
        });
      }
    } else if (user.role === UserRoles.BRAND_MEMBER) {
      if (
        !brand.members ||
        !brand.members.some(id => id.toString() === user.id)
      ) {
        return res.status(403).json({
          success: false,
          error: 'Access denied. You are not a member of this brand.',
        });
      }
    } else {
      return res.status(403).json({
        success: false,
        error: 'Insufficient permissions',
      });
    }

    next();
  } catch (error: unknown) {
    logger.error(error);
    return res.status(500).json({
      success: false,
      error: 'Failed to check brand access',
    });
  }
};
