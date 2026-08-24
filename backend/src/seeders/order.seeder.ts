import { BrandModel } from '@/entities/brand.entity';
import { OrderModel } from '@/entities/order.entity';
import { ProductModel } from '@/entities/product.entity';
import { UserModel } from '@/entities/user.entity';
import logger from '@/lib/logger';
import { OrderStatus } from '@/shared/constants/orders';
import { UserRoles } from '@/shared/constants/user';

export async function seedOrders(): Promise<void> {
  try {
    const existingOrders = await OrderModel.countDocuments();
    if (existingOrders > 0) {
      logger.info('Orders already exist, skipping seeding');
      return;
    }

    logger.info('Seeding orders...');

    const customers = await UserModel.find({ role: UserRoles.CUSTOMER });
    // Do NOT populate brand — we need the raw ObjectId for the order's brand field
    const products = await ProductModel.find();
    const brands = await BrandModel.find();

    if (
      customers.length === 0 ||
      products.length === 0 ||
      brands.length === 0
    ) {
      throw new Error('Need customers, products, and brands to seed orders.');
    }

    const statuses = [
      OrderStatus.PENDING,
      OrderStatus.PREPARING,
      OrderStatus.OUT_FOR_DELIVERY,
      OrderStatus.DELIVERED,
      OrderStatus.CANCELLED,
    ];

    // Map each brand to its commission rate so seeded orders snapshot the rate
    // (same as checkout does), letting the pre-save hook compute commission on
    // delivered orders.
    const rateByBrand = new Map<string, number>(
      brands.map(b => [b._id.toString(), b.commissionRate])
    );

    const ordersToCreate = [];

    for (let i = 0; i < customers.length; i++) {
      const customer = customers[i];
      // Each customer gets 2-3 orders
      const numOrders = 2 + (i % 2);

      for (let j = 0; j < numOrders; j++) {
        const product = products[(i * 3 + j) % products.length];
        const variant =
          product.variants && product.variants.length > 0
            ? product.variants[0]
            : null;

        const priceAtPurchase = variant ? variant.price : product.originalPrice;
        const quantity = 1 + (j % 3);
        const subtotal = priceAtPurchase * quantity;
        const shippingCost = 15;
        const status = statuses[(i + j) % statuses.length];

        const productName = product.name?.en?.name || 'Unknown Product';

        const imagePath =
          product.imagePaths && product.imagePaths.length > 0
            ? product.imagePaths[0]
            : '/uploads/products/placeholder.jpg';

        ordersToCreate.push({
          // Use the product's brand ObjectId directly (not populated)
          brand: product.brand,
          commissionRate: rateByBrand.get(product.brand.toString()),
          customer: customer._id,
          items: [
            {
              product: product._id,
              variantIndex: variant ? 0 : undefined,
              quantity,
              priceAtPurchase,
              productSnapshot: {
                name: productName,
                imagePath,
                variantDetails: variant
                  ? {
                      size: variant.size,
                      color: variant.color,
                      colorHex: variant.colorHex,
                    }
                  : undefined,
              },
            },
          ],
          subtotal,
          shippingCost,
          total: subtotal + shippingCost,
          status,
          estimatedDeliveryDate: new Date(Date.now() + 86400000 * 5),
          shippingAddress: {
            fullName: customer.fullName,
            street: `${10 + i * 5} Main Street`,
            city: i % 2 === 0 ? 'Cairo' : 'Riyadh',
            postalCode: `${11000 + i * 100}`,
            country: i % 2 === 0 ? 'Egypt' : 'Saudi Arabia',
            phone: customer.phoneNumber,
          },
          cancellationReason:
            status === OrderStatus.CANCELLED ? 'Changed my mind' : undefined,
        });
      }
    }

    // Insert orders one by one so pre-save hooks run (trackingId generation)
    for (const orderData of ordersToCreate) {
      await OrderModel.create(orderData);
    }

    logger.info('✓ Orders seeded successfully');
  } catch (error) {
    logger.error(
      'Failed to seed orders: ' +
        (error instanceof Error ? error.message : 'Unknown error')
    );
    throw error;
  }
}
