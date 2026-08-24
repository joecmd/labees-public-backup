import { FollowedBrandModel } from '@/entities/followed-brand.entity';
import { BrandModel } from '@/entities/brand.entity';
import { UserModel } from '@/entities/user.entity';
import logger from '@/lib/logger';
import { UserRoles } from '@/shared/constants/user';

export async function seedFollowedBrands(): Promise<void> {
  try {
    const existingFollows = await FollowedBrandModel.countDocuments();
    if (existingFollows > 0) {
      logger.info('Followed brands already exist, skipping seeding');
      return;
    }

    logger.info('Seeding followed brands...');

    const customers = await UserModel.find({ role: UserRoles.CUSTOMER });
    const brands = await BrandModel.find();

    if (customers.length === 0 || brands.length === 0) {
      throw new Error('Need customers and brands to seed followed brands.');
    }

    const followsToInsert = [];

    for (let i = 0; i < customers.length; i++) {
      const customer = customers[i];
      // Each customer follows 2-4 brands
      const numBrandsToFollow = Math.min(2 + (i % 3), brands.length);

      for (let j = 0; j < numBrandsToFollow; j++) {
        const brandIndex = (i + j) % brands.length;
        followsToInsert.push({
          user: customer._id,
          brand: brands[brandIndex]._id,
        });
      }
    }

    await FollowedBrandModel.insertMany(followsToInsert);

    logger.info('✓ Followed brands seeded successfully');
  } catch (error) {
    logger.error(
      'Failed to seed followed brands: ' +
        (error instanceof Error ? error.message : 'Unknown error')
    );
    throw error;
  }
}
