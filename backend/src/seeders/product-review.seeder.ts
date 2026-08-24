import { ProductReviewModel } from '@/entities/product-review.entity';
import { ProductModel } from '@/entities/product.entity';
import { UserModel } from '@/entities/user.entity';
import logger from '@/lib/logger';
import { UserRoles } from '@/shared/constants/user';

const reviewComments = [
  'Amazing product, totally worth the price!',
  'The quality is really good, highly recommend.',
  'Decent, but I expected a bit more based on the photos.',
  'Great value for money. Very satisfied with my purchase.',
  'Fast delivery and exactly as described.',
  'Not bad, but the sizing was slightly off for me.',
  'Absolutely love it! Will buy again.',
  'The material feels premium and it looks fantastic.',
  'Okay product, could be better.',
  'Exceptional quality. Customer service was also very helpful.',
];

// `title` is required on ProductReview (aligned with the API contract), so the
// seeder must provide one. Paired positionally with reviewComments.
const reviewTitles = [
  'Worth every riyal',
  'Great quality',
  'Good but not perfect',
  'Excellent value',
  'Exactly as described',
  'Slight sizing issue',
  'Love it!',
  'Premium feel',
  'It is okay',
  'Highly recommended',
];

// Deterministic ratings per (productIndex, customerIndex) to keep data stable
const ratingMatrix = [
  [5, 4, 3, 5],
  [4, 5, 4, 3],
  [3, 4, 5, 4],
  [5, 3, 4, 5],
  [4, 5, 5, 3],
  [3, 4, 3, 4],
  [5, 5, 4, 5],
  [4, 3, 5, 4],
  [3, 4, 4, 3],
  [5, 5, 3, 5],
  [4, 4, 5, 4],
  [3, 3, 4, 5],
  [5, 4, 4, 3],
  [4, 5, 3, 4],
];

export async function seedProductReviews(): Promise<void> {
  try {
    const existingReviews = await ProductReviewModel.countDocuments();
    if (existingReviews > 0) {
      logger.info('Product reviews already exist, skipping seeding');
      return;
    }

    logger.info('Seeding product reviews...');

    const customers = await UserModel.find({ role: UserRoles.CUSTOMER });
    if (customers.length === 0) {
      throw new Error('No customers found. Please run customer seeder first.');
    }

    const products = await ProductModel.find();
    if (products.length === 0) {
      throw new Error('No products found. Please run product seeder first.');
    }

    const reviewsToInsert = [];
    const seenPairs = new Set<string>();

    // Deterministically assign 2-3 customers per product
    for (let p = 0; p < products.length; p++) {
      const product = products[p];
      // Alternate between 2 and 3 reviewers per product
      const numReviews = p % 3 === 0 ? 3 : 2;

      for (let r = 0; r < numReviews; r++) {
        const customerIndex = (p + r) % customers.length;
        const customer = customers[customerIndex];

        // Guard against duplicate user+product pairs (unique index)
        const pairKey = `${customer._id}-${product._id}`;
        if (seenPairs.has(pairKey)) continue;
        seenPairs.add(pairKey);

        const rating = ratingMatrix[p % ratingMatrix.length][customerIndex % 4];
        const commentIndex = (p + customerIndex) % reviewComments.length;
        const comment = reviewComments[commentIndex];
        const title = reviewTitles[commentIndex];

        reviewsToInsert.push({
          user: customer._id,
          product: product._id,
          rating,
          title,
          comment,
        });
      }
    }

    await ProductReviewModel.insertMany(reviewsToInsert);

    logger.info('✓ Product reviews seeded successfully');
  } catch (error) {
    logger.error(
      'Failed to seed product reviews: ' +
        (error instanceof Error ? error.message : 'Unknown error')
    );
    throw error;
  }
}
