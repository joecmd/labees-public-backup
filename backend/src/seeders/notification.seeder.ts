import { BrandModel } from '@/entities/brand.entity';
import {
  NotificationCtaTargetType,
  NotificationModel,
  NotificationSectionType,
} from '@/entities/notification.entity';
import { OrderModel } from '@/entities/order.entity';
import { ProductModel } from '@/entities/product.entity';
import { UserModel } from '@/entities/user.entity';
import logger from '@/lib/logger';
import { UserRoles } from '@/shared/constants/user';

export async function seedNotifications(): Promise<void> {
  try {
    const existingNotifications = await NotificationModel.countDocuments();
    if (existingNotifications > 0) {
      logger.info('Notifications already exist, skipping seeding');
      return;
    }

    logger.info('Seeding notifications...');

    const customers = await UserModel.find({ role: UserRoles.CUSTOMER });
    if (customers.length === 0) {
      throw new Error('No customers found. Please run customer seeder first.');
    }

    const brands = await BrandModel.find().limit(3);
    const products = await ProductModel.find().limit(3);

    for (const customer of customers) {
      // Look up a real order for this customer (if available)
      const customerOrder = await OrderModel.findOne({
        customer: customer._id,
      });

      const notificationsData: any[] = [
        // 1. Welcome notification — read, 2 days ago
        {
          user: customer._id,
          sectionType: NotificationSectionType.SYSTEM_UPDATES,
          title: 'Welcome to Labees!',
          body: 'Thank you for joining our platform. Discover top brands and amazing products.',
          cta: {
            label: 'Explore',
            targetType: NotificationCtaTargetType.NONE,
          },
          isRead: true,
          readAt: new Date(Date.now() - 86400000 * 2),
        },
        // 2. Order shipped — uses real order ID when available
        {
          user: customer._id,
          sectionType: NotificationSectionType.SYSTEM_UPDATES,
          title: 'Your Order has been Shipped',
          body: customerOrder
            ? `Good news! Order ${customerOrder.trackingId} is on its way to you.`
            : 'Good news! Your latest order is on its way to you.',
          cta: {
            label: 'Track Order',
            targetType: NotificationCtaTargetType.ORDER,
            targetId: customerOrder ? customerOrder._id.toString() : undefined,
          },
          isRead: false,
        },
        // 3. Security alert — read, 1 day ago
        {
          user: customer._id,
          sectionType: NotificationSectionType.SYSTEM_UPDATES,
          title: 'Security Alert: Password Changed',
          body: 'Your account password was recently changed. If this was not you, please contact support.',
          cta: {
            label: 'Support',
            targetType: NotificationCtaTargetType.URL,
            targetId: '/help',
          },
          isRead: true,
          readAt: new Date(Date.now() - 86400000),
        },
      ];

      // 4. Brand notification — unread
      if (brands.length > 0) {
        notificationsData.push({
          user: customer._id,
          sectionType: NotificationSectionType.FOLLOWED_BRANDS,
          title: `New Collection by ${brands[0].name.en.name}`,
          body: `Check out the latest arrivals from ${brands[0].name.en.name}.`,
          cta: {
            label: 'Shop Now',
            targetType: NotificationCtaTargetType.BRAND,
            targetId: brands[0]._id.toString(),
          },
          isRead: false,
        });
      }

      // 5. Product restock notification — unread
      if (products.length > 0) {
        notificationsData.push({
          user: customer._id,
          sectionType: NotificationSectionType.FOLLOWED_BRANDS,
          title: 'Restock Alert!',
          body: 'A product you liked is back in stock.',
          cta: {
            label: 'View Product',
            targetType: NotificationCtaTargetType.PRODUCT,
            targetId: products[0]._id.toString(),
          },
          isRead: false,
        });
      }

      await NotificationModel.insertMany(notificationsData);
    }

    logger.info('✓ Notifications seeded successfully');
  } catch (error) {
    logger.error(
      'Failed to seed notifications: ' +
        (error instanceof Error ? error.message : 'Unknown error')
    );
    throw error;
  }
}
