import {
  Brand,
  BrandModel,
  FavoriteProductModel,
  FollowedBrandModel,
  Product,
  ProductModel,
} from '@/entities';
import { Types } from 'mongoose';
import ApiError from '@/shared/errors/api-error';
import {
  FavoriteProductsListResponse,
  FollowedBrandsListResponse,
} from './user-social.models';
import { UserSocialMapper } from './user-social.mapper';

type FavoriteProductDocument = Product & {
  _id: Types.ObjectId;
  brand: (Brand & { _id: Types.ObjectId }) | null;
};

type FollowedBrandDocument = Brand & {
  _id: Types.ObjectId;
};

class UserSocialService {
  async getFavoriteProducts(
    userId: string,
    page: number,
    limit: number,
    locale: string
  ): Promise<FavoriteProductsListResponse> {
    const skip = (page - 1) * limit;

    const [favorites, totalItems] = await Promise.all([
      FavoriteProductModel.find({ user: userId })
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit)
        .populate({
          path: 'product',
          populate: {
            path: 'brand',
            select: 'name imageUrl',
          },
        }),
      FavoriteProductModel.countDocuments({ user: userId }),
    ]);

    const products = favorites
      .map(
        favorite =>
          favorite.product as unknown as FavoriteProductDocument | null
      )
      .filter((product): product is FavoriteProductDocument => !!product)
      .map(product =>
        UserSocialMapper.toFavoriteProductResponse(product, locale)
      );

    return {
      products,
      pagination: UserSocialMapper.toPagination(page, limit, totalItems),
    };
  }

  async addFavoriteProduct(userId: string, productId: string): Promise<void> {
    const productExists = await ProductModel.exists({ _id: productId });
    if (!productExists) {
      throw new ApiError('Product not found', 404);
    }

    try {
      await FavoriteProductModel.create({
        user: new Types.ObjectId(userId),
        product: new Types.ObjectId(productId),
      });
    } catch (error) {
      if ((error as { code?: number }).code === 11000) {
        throw new ApiError('Product is already in your favorites.', 409);
      }
      throw error;
    }
  }

  async removeFavoriteProduct(
    userId: string,
    productId: string
  ): Promise<void> {
    const deleted = await FavoriteProductModel.findOneAndDelete({
      user: userId,
      product: productId,
    });

    if (!deleted) {
      throw new ApiError('Product is not in your favorites.', 404);
    }
  }

  async getFollowedBrands(
    userId: string,
    page: number,
    limit: number,
    locale: string
  ): Promise<FollowedBrandsListResponse> {
    const skip = (page - 1) * limit;

    const [follows, totalItems] = await Promise.all([
      FollowedBrandModel.find({ user: userId })
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit)
        .populate({
          path: 'brand',
          select: 'name imageUrl',
        }),
      FollowedBrandModel.countDocuments({ user: userId }),
    ]);

    const brands = follows
      .map(follow => follow.brand as unknown as FollowedBrandDocument | null)
      .filter((brand): brand is FollowedBrandDocument => !!brand)
      .map(brand => UserSocialMapper.toFollowedBrandResponse(brand, locale));

    return {
      brands,
      pagination: UserSocialMapper.toPagination(page, limit, totalItems),
    };
  }

  async followBrand(userId: string, brandId: string): Promise<void> {
    const brandExists = await BrandModel.exists({ _id: brandId });
    if (!brandExists) {
      throw new ApiError('Brand not found', 404);
    }

    try {
      await FollowedBrandModel.create({
        user: new Types.ObjectId(userId),
        brand: new Types.ObjectId(brandId),
      });
    } catch (error) {
      if ((error as { code?: number }).code === 11000) {
        throw new ApiError('Brand is already followed.', 409);
      }
      throw error;
    }
  }

  async unfollowBrand(userId: string, brandId: string): Promise<void> {
    const deleted = await FollowedBrandModel.findOneAndDelete({
      user: userId,
      brand: brandId,
    });

    if (!deleted) {
      throw new ApiError('Brand is not followed.', 404);
    }
  }
}

export const userSocialService = new UserSocialService();
