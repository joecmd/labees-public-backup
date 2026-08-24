import { Brand } from '@/entities/brand.entity';
import { Product } from '@/entities/product.entity';
import {
  FavoriteProductResponse,
  FollowedBrandResponse,
  PaginatedResponse,
} from './user-social.models';

type LocalizedName = {
  en?: { name?: string };
  ar?: { name?: string };
};

type ProductDocument = Product & {
  _id: { toString(): string };
  brand: (Brand & { _id: { toString(): string } }) | null;
  name: LocalizedName;
};

type BrandDocument = Brand & {
  _id: { toString(): string };
  name: LocalizedName;
};

export class UserSocialMapper {
  private static getLocalizedName(name: LocalizedName, locale: string): string {
    const lang = locale === 'ar' ? 'ar' : 'en';
    return name[lang]?.name || name.en?.name || name.ar?.name || 'Unknown';
  }

  static toFavoriteProductResponse(
    product: ProductDocument,
    locale: string
  ): FavoriteProductResponse {
    return {
      id: product._id.toString(),
      name: this.getLocalizedName(product.name, locale),
      originalPrice: product.originalPrice,
      discount: product.discount,
      discountType: product.discountType,
      currency: 'EGP',
      imagePaths: product.imagePaths,
      brand: {
        id: product.brand?._id.toString() || '',
        name: product.brand
          ? this.getLocalizedName(product.brand.name, locale)
          : 'Unknown',
        logoUrl: product.brand?.imageUrl,
      },
    };
  }

  static toFollowedBrandResponse(
    brand: BrandDocument,
    locale: string
  ): FollowedBrandResponse {
    return {
      id: brand._id.toString(),
      name: this.getLocalizedName(brand.name, locale),
      logoUrl: brand.imageUrl,
      coverImageUrl: brand.imageUrl,
      isFollowing: true,
    };
  }

  static toPagination(
    page: number,
    limit: number,
    totalItems: number
  ): PaginatedResponse {
    return {
      currentPage: page,
      totalPages: Math.ceil(totalItems / limit),
      totalItems,
      limit,
    };
  }
}
