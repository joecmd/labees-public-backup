import { UserModel } from '@/entities';
import { UserRoles } from '@/shared/constants';
import logger from '../lib/logger';
import { seedAddresses } from './address.seeder';
import { seedAdmin } from './admin.seeder';
import { seedBanners } from './banner.seeder';
import { seedBrands } from './brand.seeder';
import { seedCategories } from './category.seeder';
import { seedCustomers } from './customer.seeder';
import { seedFavoriteProducts } from './favorite-product.seeder';
import { seedFollowedBrands } from './followed-brand.seeder';
import { seedNotifications } from './notification.seeder';
import { seedOrders } from './order.seeder';
import { seedProductReviews } from './product-review.seeder';
import { seedProducts } from './product.seeder';
import { seedVendors } from './vendor.seeder';

export async function runSeeders() {
  const adminUser = await UserModel.findOne({ role: UserRoles.ADMIN });
  if (!adminUser) {
    logger.info('Admin user not found, seeding the admin...');
    await seedAdmin();
    logger.info('Admin user seeded successfully.');
  }

  // Run seeders in dependency order:
  // 1. Users (vendors, customers)
  // 2. Core catalogue (categories, brands, products)
  // 3. User-related data (addresses, follows, favorites)
  // 4. Transactional data (orders, banners)
  // 5. Content data (notifications, reviews)
  await seedVendors();
  await seedCustomers();
  await seedCategories();
  await seedBrands();
  await seedProducts();
  await seedAddresses();
  await seedFollowedBrands();
  await seedFavoriteProducts();
  await seedOrders();
  await seedBanners();
  await seedNotifications();
  await seedProductReviews();
}
