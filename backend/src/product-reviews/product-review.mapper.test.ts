import assert from 'node:assert/strict';
import test from 'node:test';
import { PopulatedReview, ProductReviewMapper } from './product-review.mapper';

test('my review response includes localized product context', () => {
  const now = new Date('2026-07-16T00:00:00.000Z');
  const review = {
    _id: { toString: () => 'review-1' },
    user: {
      _id: { toString: () => 'user-1' },
      fullName: 'Yousef',
    },
    product: {
      _id: { toString: () => 'product-1' },
      name: {
        en: { name: 'Eye Cream' },
        ar: { name: 'كريم العين' },
      },
      imagePaths: ['https://example.com/eye-cream.jpg'],
    },
    rating: 5,
    title: 'Great',
    comment: 'Works well',
    createdAt: now,
    updatedAt: now,
  } satisfies PopulatedReview;

  const response = ProductReviewMapper.toReviewResponse(review, 'ar');

  assert.deepEqual(response.product, {
    id: 'product-1',
    name: 'كريم العين',
    imageUrl: 'https://example.com/eye-cream.jpg',
  });
});
