import { FavoriteProductModel } from '@/entities/favorite-product.entity';
import { ProductModel } from '@/entities/product.entity';
import { UserModel } from '@/entities/user.entity';
import logger from '@/lib/logger';
import { UserRoles } from '@/shared/constants/user';

export async function seedFavoriteProducts(): Promise<void> {
  try {
    const existingFavorites = await FavoriteProductModel.countDocuments();
    if (existingFavorites > 0) {
      logger.info('Favorite products already exist, skipping seeding');
      return;
    }

    logger.info('Seeding favorite products...');

    const customers = await UserModel.find({ role: UserRoles.CUSTOMER });
    const products = await ProductModel.find();

    if (customers.length === 0 || products.length === 0) {
      throw new Error('Need customers and products to seed favorites.');
    }

    const favoritesToInsert = [];
    const seenPairs = new Set<string>();

    // Deterministic assignment: each customer favorites specific product indices
    const favoriteAssignments: number[][] = [
      [0, 3, 7, 10], // Customer 0: 4 favorites
      [1, 5, 9], // Customer 1: 3 favorites
      [2, 4, 6, 8, 12], // Customer 2: 5 favorites
      [0, 6, 11], // Customer 3: 3 favorites
    ];

    for (let i = 0; i < customers.length; i++) {
      const customer = customers[i];
      const productIndices =
        favoriteAssignments[i % favoriteAssignments.length];

      for (const prodIdx of productIndices) {
        if (prodIdx >= products.length) continue;

        const pairKey = `${customer._id}-${products[prodIdx]._id}`;
        if (seenPairs.has(pairKey)) continue;
        seenPairs.add(pairKey);

        favoritesToInsert.push({
          user: customer._id,
          product: products[prodIdx]._id,
        });
      }
    }

    await FavoriteProductModel.insertMany(favoritesToInsert);

    logger.info('✓ Favorite products seeded successfully');
  } catch (error) {
    logger.error(
      'Failed to seed favorite products: ' +
        (error instanceof Error ? error.message : 'Unknown error')
    );
    throw error;
  }
}
