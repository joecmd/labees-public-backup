import { OrderModel, ProductModel, ProductReviewModel } from '@/entities';
import { BrandModel } from '@/entities/brand.entity';
import ApiError from '@/shared/errors/api-error';
import { OrderStatus } from '@/shared/constants/orders';
import { UserRoles } from '@/shared/constants/user';
import { Types } from 'mongoose';
import { PopulatedReview, ProductReviewMapper } from './product-review.mapper';
import {
  AddProductReviewRequest,
  ProductReviewResponse,
  ProductReviewsListResponse,
  UpdateProductReviewRequest,
} from './product-review.models';

type AggregatedProductReviewsSummary = {
  _id: null;
  averageRating: number;
  totalReviews: number;
  dist1: number;
  dist2: number;
  dist3: number;
  dist4: number;
  dist5: number;
};

class ProductReviewService {
  private async ensureProductExists(productId: string): Promise<void> {
    const productExists = await ProductModel.exists({ _id: productId });

    if (!productExists) {
      throw new ApiError('Product not found', 404);
    }
  }

  private async ensureUserCanReviewProduct(
    userId: string,
    productId: string
  ): Promise<void> {
    const deliveredOrderExists = await OrderModel.exists({
      customer: new Types.ObjectId(userId),
      status: OrderStatus.DELIVERED,
      'items.product': new Types.ObjectId(productId),
    });

    if (!deliveredOrderExists) {
      throw new ApiError(
        'You can only review products you have purchased and received.',
        403
      );
    }
  }

  async getProductReviews(
    productId: string,
    page: number,
    limit: number
  ): Promise<ProductReviewsListResponse> {
    await this.ensureProductExists(productId);

    const skip = (page - 1) * limit;
    const productObjectId = new Types.ObjectId(productId);

    const [reviews, totalItems, aggregatedSummary] = await Promise.all([
      ProductReviewModel.find({ product: productObjectId })
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit)
        .populate({
          path: 'user',
          select: 'fullName',
        })
        .lean<PopulatedReview[]>(),
      ProductReviewModel.countDocuments({ product: productObjectId }),
      ProductReviewModel.aggregate<AggregatedProductReviewsSummary>([
        {
          $match: {
            product: productObjectId,
          },
        },
        {
          $group: {
            _id: null,
            averageRating: { $avg: '$rating' },
            totalReviews: { $sum: 1 },
            dist1: { $sum: { $cond: [{ $eq: ['$rating', 1] }, 1, 0] } },
            dist2: { $sum: { $cond: [{ $eq: ['$rating', 2] }, 1, 0] } },
            dist3: { $sum: { $cond: [{ $eq: ['$rating', 3] }, 1, 0] } },
            dist4: { $sum: { $cond: [{ $eq: ['$rating', 4] }, 1, 0] } },
            dist5: { $sum: { $cond: [{ $eq: ['$rating', 5] }, 1, 0] } },
          },
        },
      ]),
    ]);

    const summaryRow = aggregatedSummary[0];
    const ratingDistribution = {
      1: summaryRow?.dist1 ?? 0,
      2: summaryRow?.dist2 ?? 0,
      3: summaryRow?.dist3 ?? 0,
      4: summaryRow?.dist4 ?? 0,
      5: summaryRow?.dist5 ?? 0,
    } as Record<1 | 2 | 3 | 4 | 5, number>;

    return {
      summary: ProductReviewMapper.toSummary(
        summaryRow?.averageRating ?? 0,
        summaryRow?.totalReviews ?? 0,
        ratingDistribution
      ),
      reviews: reviews.map(review =>
        ProductReviewMapper.toReviewResponse(review)
      ),
      pagination: ProductReviewMapper.toPagination(page, limit, totalItems),
    };
  }

  async getMyReviews(
    userId: string,
    page: number,
    limit: number,
    locale: string = 'en'
  ): Promise<Omit<ProductReviewsListResponse, 'summary'>> {
    const skip = (page - 1) * limit;
    const userObjectId = new Types.ObjectId(userId);

    const [reviews, totalItems] = await Promise.all([
      ProductReviewModel.find({ user: userObjectId })
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit)
        .populate({ path: 'user', select: 'fullName' })
        .populate({ path: 'product', select: 'name imagePaths' })
        .lean<PopulatedReview[]>(),
      ProductReviewModel.countDocuments({ user: userObjectId }),
    ]);

    return {
      reviews: reviews.map(review =>
        ProductReviewMapper.toReviewResponse(review, locale)
      ),
      pagination: ProductReviewMapper.toPagination(page, limit, totalItems),
    };
  }

  async addProductReview(
    userId: string,
    productId: string,
    data: AddProductReviewRequest
  ): Promise<ProductReviewResponse> {
    await this.ensureProductExists(productId);
    await this.ensureUserCanReviewProduct(userId, productId);

    try {
      const created = await ProductReviewModel.create({
        user: new Types.ObjectId(userId),
        product: new Types.ObjectId(productId),
        rating: data.rating,
        title: data.title,
        comment: data.comment,
      });

      const populated = await ProductReviewModel.findById(created._id)
        .populate({
          path: 'user',
          select: 'fullName',
        })
        .lean<PopulatedReview | null>();

      if (!populated) {
        throw new ApiError('Failed to load created review.', 500);
      }

      return ProductReviewMapper.toReviewResponse(populated);
    } catch (error) {
      if ((error as { code?: number }).code === 11000) {
        throw new ApiError('You have already reviewed this product.', 409);
      }

      throw error;
    }
  }

  async updateProductReview(
    userId: string,
    productId: string,
    reviewId: string,
    data: UpdateProductReviewRequest
  ): Promise<ProductReviewResponse> {
    await this.ensureProductExists(productId);

    const existingReview = await ProductReviewModel.findById(reviewId)
      .select({ _id: 1, user: 1, product: 1 })
      .lean<{
        _id: Types.ObjectId;
        user: Types.ObjectId;
        product: Types.ObjectId;
      } | null>();

    if (!existingReview) {
      throw new ApiError('Review not found.', 404);
    }

    if (existingReview.product.toString() !== productId) {
      throw new ApiError('Review not found for this product.', 404);
    }

    if (existingReview.user.toString() !== userId) {
      throw new ApiError('You can only update your own review.', 403);
    }

    const updatedReview = await ProductReviewModel.findByIdAndUpdate(
      reviewId,
      {
        $set: data,
      },
      {
        new: true,
        runValidators: true,
      }
    )
      .populate({
        path: 'user',
        select: 'fullName',
      })
      .lean<PopulatedReview | null>();

    if (!updatedReview) {
      throw new ApiError('Review not found for this product.', 404);
    }

    return ProductReviewMapper.toReviewResponse(updatedReview);
  }

  async deleteProductReview(
    userId: string,
    productId: string,
    reviewId: string,
    userRole?: string
  ): Promise<void> {
    await this.ensureProductExists(productId);

    const existingReview = await ProductReviewModel.findById(reviewId)
      .select({ _id: 1, user: 1, product: 1 })
      .lean<{
        _id: Types.ObjectId;
        user: Types.ObjectId;
        product: Types.ObjectId;
      } | null>();

    if (!existingReview) {
      throw new ApiError('Review not found.', 404);
    }

    if (existingReview.product.toString() !== productId) {
      throw new ApiError('Review not found for this product.', 404);
    }

    // Allow brand owners to delete reviews on their own products
    const isAuthor = existingReview.user.toString() === userId;

    if (!isAuthor) {
      if (userRole === UserRoles.ADMIN || userRole === UserRoles.SUPER_ADMIN) {
        // Admin and super_admin can delete any review
      } else if (userRole === 'brand_owner') {
        // Verify this brand_owner owns the product's brand
        const product = await ProductModel.findById(productId)
          .select({ brand: 1 })
          .lean<{ brand: Types.ObjectId } | null>();
        if (!product) {
          throw new ApiError('Review not found for this product.', 404);
        }
        const brand = await BrandModel.findOne({
          _id: product.brand,
          owner: new Types.ObjectId(userId),
        })
          .select({ _id: 1 })
          .lean();
        if (!brand) {
          throw new ApiError(
            "You can only delete reviews on your own brand's products.",
            403
          );
        }
      } else {
        throw new ApiError('You can only delete your own review.', 403);
      }
    }

    const deletedReview = await ProductReviewModel.findByIdAndDelete(reviewId);

    if (!deletedReview) {
      throw new ApiError('Review not found.', 404);
    }
  }
}

export const productReviewService = new ProductReviewService();
