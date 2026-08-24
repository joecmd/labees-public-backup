import assert from 'node:assert/strict';
import { test } from 'node:test';
import { OrderModel, ProductModel, ProductReviewModel } from '@/entities';
import { OrderStatus } from '@/shared/constants/orders';
import { Types } from 'mongoose';
import { productReviewService } from './product-review.service';

const originalProductExists = ProductModel.exists;
const originalOrderExists = OrderModel.exists;

const originalReviewFind = ProductReviewModel.find;
const originalReviewCountDocuments = ProductReviewModel.countDocuments;
const originalReviewAggregate = ProductReviewModel.aggregate;
const originalReviewCreate = ProductReviewModel.create;
const originalReviewFindById = ProductReviewModel.findById;
const originalReviewFindByIdAndUpdate = ProductReviewModel.findByIdAndUpdate;
const originalReviewFindByIdAndDelete = ProductReviewModel.findByIdAndDelete;

function restoreAllMocks() {
  (ProductModel as { exists: typeof ProductModel.exists }).exists =
    originalProductExists;
  (OrderModel as { exists: typeof OrderModel.exists }).exists =
    originalOrderExists;

  (ProductReviewModel as { find: typeof ProductReviewModel.find }).find =
    originalReviewFind;
  (
    ProductReviewModel as {
      countDocuments: typeof ProductReviewModel.countDocuments;
    }
  ).countDocuments = originalReviewCountDocuments;
  (
    ProductReviewModel as {
      aggregate: typeof ProductReviewModel.aggregate;
    }
  ).aggregate = originalReviewAggregate;
  (ProductReviewModel as { create: typeof ProductReviewModel.create }).create =
    originalReviewCreate;
  (
    ProductReviewModel as {
      findById: typeof ProductReviewModel.findById;
    }
  ).findById = originalReviewFindById;
  (
    ProductReviewModel as {
      findByIdAndUpdate: typeof ProductReviewModel.findByIdAndUpdate;
    }
  ).findByIdAndUpdate = originalReviewFindByIdAndUpdate;
  (
    ProductReviewModel as {
      findByIdAndDelete: typeof ProductReviewModel.findByIdAndDelete;
    }
  ).findByIdAndDelete = originalReviewFindByIdAndDelete;
}

function withRestoredMocks(fn: () => Promise<void>) {
  return async () => {
    try {
      await fn();
    } finally {
      restoreAllMocks();
    }
  };
}

function makeReview(overrides: Record<string, unknown> = {}) {
  return {
    _id: new Types.ObjectId(),
    user: {
      _id: new Types.ObjectId(),
      fullName: 'John Doe',
    },
    rating: 5,
    title: 'Perfect quality',
    comment: 'Perfect quality',
    createdAt: new Date('2026-03-01T10:00:00.000Z'),
    updatedAt: new Date('2026-03-01T10:00:00.000Z'),
    ...overrides,
  };
}

function makeReviewFindChain(items: unknown[]) {
  return {
    sort: () => ({
      skip: () => ({
        limit: () => ({
          populate: () => ({
            lean: async () => items,
          }),
        }),
      }),
    }),
  };
}

function makeFindByIdChain(item: unknown) {
  return {
    select: () => ({
      lean: async () => item,
    }),
    populate: () => ({
      lean: async () => item,
    }),
  };
}

function makeFindByIdAndUpdateChain(item: unknown) {
  return {
    populate: () => ({
      lean: async () => item,
    }),
  };
}

test(
  'getProductReviews returns paginated reviews with summary',
  withRestoredMocks(async () => {
    const productId = new Types.ObjectId().toString();

    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: productId });

    (ProductReviewModel as { find: (...args: unknown[]) => unknown }).find =
      () => makeReviewFindChain([makeReview(), makeReview({ rating: 4 })]);

    (
      ProductReviewModel as {
        countDocuments: (...args: unknown[]) => unknown;
      }
    ).countDocuments = async () => 2;

    (
      ProductReviewModel as {
        aggregate: (...args: unknown[]) => unknown;
      }
    ).aggregate = async () => [
      {
        _id: null,
        averageRating: 4.5,
        totalReviews: 2,
      },
    ];

    const result = await productReviewService.getProductReviews(
      productId,
      1,
      20
    );

    assert.equal(result.summary.averageRating, 4.5);
    assert.equal(result.summary.totalReviews, 2);
    assert.equal(result.reviews.length, 2);
    assert.equal(result.reviews[0].user.fullName, 'John Doe');
    assert.deepEqual(result.pagination, {
      currentPage: 1,
      totalPages: 1,
      totalItems: 2,
      limit: 20,
    });
  })
);

test(
  'addProductReview creates review when user purchased delivered product',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const productId = new Types.ObjectId().toString();
    let created = false;

    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: productId });

    (OrderModel as { exists: (...args: unknown[]) => unknown }).exists = async (
      query: unknown
    ) => {
      const parsed = query as Record<string, unknown>;
      assert.equal(parsed.status, OrderStatus.DELIVERED);
      return { _id: new Types.ObjectId() };
    };

    const createdReviewId = new Types.ObjectId();
    (ProductReviewModel as { create: (...args: unknown[]) => unknown }).create =
      async () => {
        created = true;
        return { _id: createdReviewId };
      };

    (
      ProductReviewModel as { findById: (...args: unknown[]) => unknown }
    ).findById = () => makeFindByIdChain(makeReview({ _id: createdReviewId }));

    await productReviewService.addProductReview(userId, productId, {
      rating: 5,
      title: 'Loved it',
      comment: 'Amazing',
    });

    assert.equal(created, true);
  })
);

test(
  'addProductReview throws 403 when user has not purchased delivered product',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const productId = new Types.ObjectId().toString();

    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: productId });

    (OrderModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => null;

    await assert.rejects(
      () =>
        productReviewService.addProductReview(userId, productId, {
          rating: 4,
          title: 'Solid',
          comment: 'Solid product',
        }),
      error => {
        const e = error as { statusCode?: number; message?: string };
        assert.equal(e.statusCode, 403);
        assert.equal(
          e.message,
          'You can only review products you have purchased and received.'
        );
        return true;
      }
    );
  })
);

test(
  'addProductReview throws 409 for duplicate reviews',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const productId = new Types.ObjectId().toString();

    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: productId });

    (OrderModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: new Types.ObjectId() });

    (ProductReviewModel as { create: (...args: unknown[]) => unknown }).create =
      async () => {
        const duplicate = new Error('duplicate key') as Error & {
          code?: number;
        };
        duplicate.code = 11000;
        throw duplicate;
      };

    await assert.rejects(
      () =>
        productReviewService.addProductReview(userId, productId, {
          rating: 5,
          title: 'Great',
          comment: 'Great product',
        }),
      error => {
        const e = error as { statusCode?: number; message?: string };
        assert.equal(e.statusCode, 409);
        assert.equal(e.message, 'You have already reviewed this product.');
        return true;
      }
    );
  })
);

test(
  'updateProductReview updates and returns user review',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const productId = new Types.ObjectId().toString();
    const reviewId = new Types.ObjectId().toString();

    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: productId });

    (
      ProductReviewModel as { findById: (...args: unknown[]) => unknown }
    ).findById = () =>
      makeFindByIdChain({
        _id: new Types.ObjectId(reviewId),
        user: new Types.ObjectId(userId),
        product: new Types.ObjectId(productId),
      });

    (
      ProductReviewModel as {
        findByIdAndUpdate: (...args: unknown[]) => unknown;
      }
    ).findByIdAndUpdate = () =>
      makeFindByIdAndUpdateChain(makeReview({ rating: 3, comment: 'Good' }));

    const review = await productReviewService.updateProductReview(
      userId,
      productId,
      reviewId,
      {
        rating: 3,
        comment: 'Good',
      }
    );

    assert.equal(review.rating, 3);
    assert.equal(review.comment, 'Good');
    assert.equal(review.user.fullName, 'John Doe');
  })
);

test(
  'updateProductReview throws 404 when review is missing',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const productId = new Types.ObjectId().toString();
    const reviewId = new Types.ObjectId().toString();

    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: productId });

    (
      ProductReviewModel as {
        findById: (...args: unknown[]) => unknown;
      }
    ).findById = () => makeFindByIdChain(null);

    await assert.rejects(
      () =>
        productReviewService.updateProductReview(userId, productId, reviewId, {
          rating: 2,
        }),
      error => {
        const e = error as { statusCode?: number; message?: string };
        assert.equal(e.statusCode, 404);
        assert.equal(e.message, 'Review not found.');
        return true;
      }
    );
  })
);

test(
  'updateProductReview throws 404 when review does not belong to product',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const productId = new Types.ObjectId().toString();
    const reviewId = new Types.ObjectId().toString();

    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: productId });

    (
      ProductReviewModel as { findById: (...args: unknown[]) => unknown }
    ).findById = () =>
      makeFindByIdChain({
        _id: new Types.ObjectId(reviewId),
        user: new Types.ObjectId(userId),
        product: new Types.ObjectId(),
      });

    await assert.rejects(
      () =>
        productReviewService.updateProductReview(userId, productId, reviewId, {
          rating: 2,
        }),
      error => {
        const e = error as { statusCode?: number; message?: string };
        assert.equal(e.statusCode, 404);
        assert.equal(e.message, 'Review not found for this product.');
        return true;
      }
    );
  })
);

test(
  'updateProductReview throws 403 when review does not belong to user',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const productId = new Types.ObjectId().toString();
    const reviewId = new Types.ObjectId().toString();

    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: productId });

    (
      ProductReviewModel as { findById: (...args: unknown[]) => unknown }
    ).findById = () =>
      makeFindByIdChain({
        _id: new Types.ObjectId(reviewId),
        user: new Types.ObjectId(),
        product: new Types.ObjectId(productId),
      });

    await assert.rejects(
      () =>
        productReviewService.updateProductReview(userId, productId, reviewId, {
          rating: 2,
        }),
      error => {
        const e = error as { statusCode?: number; message?: string };
        assert.equal(e.statusCode, 403);
        assert.equal(e.message, 'You can only update your own review.');
        return true;
      }
    );
  })
);

test(
  'deleteProductReview removes user review',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const productId = new Types.ObjectId().toString();
    const reviewId = new Types.ObjectId().toString();
    let deleted = false;

    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: productId });

    (
      ProductReviewModel as { findById: (...args: unknown[]) => unknown }
    ).findById = () =>
      makeFindByIdChain({
        _id: new Types.ObjectId(reviewId),
        user: new Types.ObjectId(userId),
        product: new Types.ObjectId(productId),
      });

    (
      ProductReviewModel as {
        findByIdAndDelete: (...args: unknown[]) => unknown;
      }
    ).findByIdAndDelete = async () => {
      deleted = true;
      return { _id: new Types.ObjectId() };
    };

    await productReviewService.deleteProductReview(
      userId,
      productId,
      reviewId,
      'customer'
    );

    assert.equal(deleted, true);
  })
);

test(
  'deleteProductReview throws 404 when review does not exist',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const productId = new Types.ObjectId().toString();
    const reviewId = new Types.ObjectId().toString();

    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: productId });

    (
      ProductReviewModel as {
        findById: (...args: unknown[]) => unknown;
      }
    ).findById = () => makeFindByIdChain(null);

    await assert.rejects(
      () =>
        productReviewService.deleteProductReview(userId, productId, reviewId),
      error => {
        const e = error as { statusCode?: number; message?: string };
        assert.equal(e.statusCode, 404);
        assert.equal(e.message, 'Review not found.');
        return true;
      }
    );
  })
);

test(
  'deleteProductReview throws 403 when review does not belong to user',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const productId = new Types.ObjectId().toString();
    const reviewId = new Types.ObjectId().toString();

    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: productId });

    (
      ProductReviewModel as { findById: (...args: unknown[]) => unknown }
    ).findById = () =>
      makeFindByIdChain({
        _id: new Types.ObjectId(reviewId),
        user: new Types.ObjectId(),
        product: new Types.ObjectId(productId),
      });

    await assert.rejects(
      () =>
        productReviewService.deleteProductReview(userId, productId, reviewId),
      error => {
        const e = error as { statusCode?: number; message?: string };
        assert.equal(e.statusCode, 403);
        assert.equal(e.message, 'You can only delete your own review.');
        return true;
      }
    );
  })
);
