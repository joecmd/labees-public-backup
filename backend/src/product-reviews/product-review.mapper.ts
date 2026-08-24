import {
  ProductReviewResponse,
  ProductReviewsPagination,
  ProductReviewsSummary,
} from './product-review.models';
import type { Types } from 'mongoose';

type ReviewProductName =
  | string
  | {
      en?: { name?: string };
      ar?: { name?: string };
    };

export type PopulatedReview = {
  _id: { toString(): string };
  user: {
    _id: { toString(): string };
    fullName: string;
  } | null;
  product?:
    | Types.ObjectId
    | {
        _id: { toString(): string };
        name?: ReviewProductName;
        imagePaths?: string[];
      }
    | null;
  rating: number;
  title: string;
  comment: string;
  createdAt: Date;
  updatedAt: Date;
};

export class ProductReviewMapper {
  private static localizedProductName(
    name: ReviewProductName | undefined,
    locale: string
  ): string {
    if (!name) return 'Untitled';
    if (typeof name === 'string') return name;
    const language = locale === 'ar' ? 'ar' : 'en';
    return name[language]?.name || name.en?.name || 'Untitled';
  }

  static toReviewResponse(
    review: PopulatedReview,
    locale: string = 'en'
  ): ProductReviewResponse {
    const populatedProduct =
      review.product &&
      typeof review.product === 'object' &&
      'name' in review.product
        ? review.product
        : null;

    return {
      id: review._id.toString(),
      user: {
        id: review.user?._id.toString() || '',
        fullName: review.user?.fullName || 'Unknown User',
      },
      rating: review.rating,
      title: review.title,
      comment: review.comment,
      product: populatedProduct
        ? {
            id: populatedProduct._id.toString(),
            name: this.localizedProductName(populatedProduct.name, locale),
            imageUrl: populatedProduct.imagePaths?.[0],
          }
        : undefined,
      createdAt: review.createdAt,
      updatedAt: review.updatedAt,
    };
  }

  static toSummary(
    averageRating: number,
    totalReviews: number,
    ratingDistribution: Record<1 | 2 | 3 | 4 | 5, number> = {
      1: 0,
      2: 0,
      3: 0,
      4: 0,
      5: 0,
    }
  ): ProductReviewsSummary {
    const roundedAverage = Math.round(averageRating * 10) / 10;

    return {
      averageRating: Number.isNaN(roundedAverage) ? 0 : roundedAverage,
      totalReviews,
      ratingDistribution,
    };
  }

  static toPagination(
    page: number,
    limit: number,
    totalItems: number
  ): ProductReviewsPagination {
    return {
      currentPage: page,
      totalPages: Math.ceil(totalItems / limit),
      totalItems,
      limit,
    };
  }
}
