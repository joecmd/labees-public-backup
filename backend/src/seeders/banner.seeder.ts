import { BannerModel, BannerEntityTypes } from '@/entities/banner.entity';
import { BrandModel } from '@/entities/brand.entity';
import { ProductModel } from '@/entities/product.entity';
import logger from '@/lib/logger';

export async function seedBanners(): Promise<void> {
  try {
    const existingBanners = await BannerModel.countDocuments();
    if (existingBanners > 0) {
      logger.info('Banners already exist, skipping seeding');
      return;
    }

    logger.info('Seeding banners...');

    const brands = await BrandModel.find().limit(3);
    const products = await ProductModel.find().limit(3);

    if (brands.length === 0 || products.length === 0) {
      throw new Error('Need brands and products to seed banners.');
    }

    // Wide Pexels campaign images (light w=1200 variants) advertising local
    // brands + featured products. Full https:// URLs pass through the mobile
    // ImageHelper unchanged.
    const banner = (id: number): string =>
      `https://images.pexels.com/photos/${id}/pexels-photo-${id}.jpeg?auto=compress&cs=tinysrgb&w=1200`;

    const bannersToInsert = [
      {
        imageUrl: banner(996329),
        entityType: BannerEntityTypes.BRAND,
        entityId: brands[0]._id,
        isActive: true,
        order: 1,
      },
      {
        imageUrl: banner(1926769),
        entityType: BannerEntityTypes.PRODUCT,
        entityId: products[0]._id,
        isActive: true,
        order: 2,
      },
      {
        imageUrl: banner(5119211),
        entityType: BannerEntityTypes.BRAND,
        entityId: brands.length > 1 ? brands[1]._id : brands[0]._id,
        isActive: true,
        order: 3,
      },
      {
        imageUrl: banner(934070),
        entityType: BannerEntityTypes.PRODUCT,
        entityId: products.length > 1 ? products[1]._id : products[0]._id,
        isActive: true,
        order: 4,
      },
      {
        imageUrl: banner(1488463),
        entityType: BannerEntityTypes.BRAND,
        entityId: brands.length > 2 ? brands[2]._id : brands[0]._id,
        isActive: true,
        order: 5,
      },
    ];

    await BannerModel.insertMany(bannersToInsert);

    logger.info('✓ Banners seeded successfully');
  } catch (error) {
    logger.error(
      'Failed to seed banners: ' +
        (error instanceof Error ? error.message : 'Unknown error')
    );
    throw error;
  }
}
