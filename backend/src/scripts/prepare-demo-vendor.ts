import { BrandModel } from '@/entities/brand.entity';
import { ProductModel } from '@/entities/product.entity';
import { UserModel } from '@/entities/user.entity';
import { connectDB } from '@/lib/database';
import { DEFAULT_COMMISSION_RATE } from '@/shared/constants/commission';
import { effectiveProductPrice } from '@/shared/utils/product-pricing';
import mongoose, { Types } from 'mongoose';

const RUN_KEY = 'prepare-athlet974-demo-2026-07-30';
const VENDOR_EMAIL = 'fareedessamaljeldah@gmail.com';
const CUSTOMER_EMAIL = 'marketfire@proton.me';
const ADMIN_EMAIL = 'admin@labees.com';
const BRAND_NAME = 'ATHLET974';
const DAY = 24 * 60 * 60 * 1000;

const demoOrders = [
  { number: 1, daysAgo: 82, status: 'delivered', quantity: 1 },
  { number: 2, daysAgo: 68, status: 'delivered', quantity: 2 },
  { number: 3, daysAgo: 54, status: 'delivered', quantity: 1 },
  { number: 4, daysAgo: 39, status: 'delivered', quantity: 1 },
  { number: 5, daysAgo: 21, status: 'delivered', quantity: 2 },
  { number: 6, daysAgo: 11, status: 'cancelled', quantity: 1 },
  { number: 7, daysAgo: 4, status: 'out_for_delivery', quantity: 1 },
  { number: 8, daysAgo: 2, status: 'preparing', quantity: 2 },
  { number: 9, daysAgo: 0, status: 'pending', quantity: 1 },
] as const;

function localizedName(value: unknown, fallback: string) {
  if (typeof value === 'string') return value;
  const content = value as
    | { en?: { name?: string }; ar?: { name?: string } }
    | undefined;
  return content?.en?.name || content?.ar?.name || fallback;
}

function statusHistory(status: string, createdAt: Date) {
  const at = (days: number) => new Date(createdAt.getTime() + days * DAY);
  const history = [{ status: 'pending', timestamp: createdAt }];
  if (status === 'pending') return history;
  if (status === 'cancelled') {
    history.push({ status: 'cancelled', timestamp: at(1) });
    return history;
  }
  history.push({ status: 'preparing', timestamp: at(1) });
  if (status === 'preparing') return history;
  history.push({ status: 'out_for_delivery', timestamp: at(2) });
  if (status === 'delivered') {
    history.push({ status: 'delivered', timestamp: at(3) });
  }
  return history;
}

function requireDemoPassword(name: string) {
  const value = String(process.env[name] || '');
  if (value.length < 12 || !/[A-Z]/.test(value) || !/[a-z]/.test(value)) {
    throw new Error(
      `${name} must be a strong password of at least 12 characters`
    );
  }
  return value;
}

async function main() {
  const apply = process.argv.includes('--apply');
  await connectDB();
  const db = mongoose.connection.db;
  if (!db) throw new Error('Database connection is unavailable');

  const [vendor, customer, admin, brand] = await Promise.all([
    UserModel.findOne({ email: VENDOR_EMAIL }),
    UserModel.findOne({ email: CUSTOMER_EMAIL }),
    UserModel.findOne({ email: ADMIN_EMAIL }),
    BrandModel.findOne({ 'name.en.name': BRAND_NAME }),
  ]);
  if (!vendor || vendor.role !== 'brand_owner') {
    throw new Error(`Vendor account ${VENDOR_EMAIL} was not found`);
  }
  if (!customer || customer.role !== 'customer') {
    throw new Error(`Test customer ${CUSTOMER_EMAIL} was not found`);
  }
  if (!admin || admin.role !== 'admin') {
    throw new Error(`Admin account ${ADMIN_EMAIL} was not found`);
  }
  if (!brand || String(brand.owner) !== vendor.id) {
    throw new Error(`${BRAND_NAME} is not owned by the retained vendor`);
  }

  const product = await ProductModel.findOne({ brand: brand._id }).sort({
    createdAt: -1,
  });
  if (!product) throw new Error(`${BRAND_NAME} needs at least one product`);

  const trackingIds = demoOrders.map(
    order => `DEMO-ATHLET-${String(order.number).padStart(3, '0')}`
  );
  const existingOrders = await db.collection('orders').countDocuments({
    trackingId: { $in: trackingIds },
  });
  const existingReview = await db.collection('productreviews').countDocuments({
    user: customer._id,
    product: product._id,
    demoData: true,
  });
  const existingCoupon = await db
    .collection('coupons')
    .countDocuments({ code: 'ATHLET10' });

  console.log(
    JSON.stringify(
      {
        mode: apply ? 'apply' : 'dry-run',
        vendor: { email: vendor.email, brand: BRAND_NAME },
        customer: customer.email,
        product: localizedName(product.name, product.id),
        demoOrders: {
          desired: demoOrders.length,
          existing: existingOrders,
          toCreate: demoOrders.length - existingOrders,
        },
        demoReview: {
          existing: existingReview,
          toCreate: existingReview ? 0 : 1,
        },
        tutorialCoupon: { existing: existingCoupon, upsert: true },
        externalPayments: 0,
        deliveryBookings: 0,
        settlements: 0,
      },
      null,
      2
    )
  );
  if (!apply) return;

  const vendorPassword = requireDemoPassword('LABEES_DEMO_VENDOR_PASSWORD');
  const customerPassword = requireDemoPassword('LABEES_DEMO_CUSTOMER_PASSWORD');
  vendor.password = vendorPassword;
  vendor.accountStatus = 'active';
  vendor.isSuspended = false;
  customer.password = customerPassword;
  customer.fullName = 'Labees Test Customer';
  customer.accountStatus = 'active';
  customer.isSuspended = false;
  await Promise.all([vendor.save(), customer.save()]);

  await BrandModel.updateOne(
    { _id: brand._id },
    { $set: { couponsEnabled: true, isShowcase: false } }
  );

  const unitPrice = effectiveProductPrice(product);
  const productName = localizedName(product.name, 'ATHLET974 product');
  const imagePath = product.imagePaths?.[0] || '';
  const commissionRate = brand.commissionRate ?? DEFAULT_COMMISSION_RATE;
  const now = new Date();
  const orderDocuments = demoOrders.map(spec => {
    const createdAt = new Date(now.getTime() - spec.daysAgo * DAY);
    const subtotal = Number((unitPrice * spec.quantity).toFixed(2));
    const shippingCost = spec.number % 3 === 0 ? 0 : 20;
    const discount = spec.number === 5 ? 15 : 0;
    const delivered = spec.status === 'delivered';
    const commissionAmount = delivered
      ? Number((subtotal * commissionRate).toFixed(2))
      : undefined;
    return {
      _id: new Types.ObjectId(),
      trackingId: `DEMO-ATHLET-${String(spec.number).padStart(3, '0')}`,
      brand: brand._id,
      customer: customer._id,
      items: [
        {
          product: product._id,
          variantIndex: 0,
          quantity: spec.quantity,
          priceAtPurchase: unitPrice,
          productSnapshot: {
            name: productName,
            imagePath,
            variantDetails: {
              size: product.variants?.[0]?.size || 'One Size',
              color: product.variants?.[0]?.color || 'As shown',
              colorHex: product.variants?.[0]?.colorHex || '#263141',
            },
          },
        },
      ],
      subtotal,
      shippingCost,
      discount,
      total: Number((subtotal + shippingCost - discount).toFixed(2)),
      status: spec.status,
      statusHistory: statusHistory(spec.status, createdAt),
      estimatedDeliveryDate: new Date(createdAt.getTime() + 5 * DAY),
      deliveredAt: delivered
        ? new Date(createdAt.getTime() + 3 * DAY)
        : undefined,
      commissionRate,
      commissionAmount,
      vendorPayout: delivered
        ? Number((subtotal - (commissionAmount || 0)).toFixed(2))
        : undefined,
      shippingAddress: {
        fullName: 'Labees Test Customer',
        street: 'Demo Street 10',
        city: 'Doha',
        postalCode: '00000',
        country: 'Qatar',
        phone: '+97450000000',
        zone: 'Demo Zone',
        buildingNumber: '10',
        label: 'Tutorial address',
        coordinates: { lat: 25.2854, lng: 51.531 },
      },
      adminNotes: [
        {
          text: 'Tutorial/demo order only. Do not collect payment or book delivery.',
          admin: admin._id,
          createdAt,
        },
      ],
      demoData: true,
      createdAt,
      updatedAt: delivered
        ? new Date(createdAt.getTime() + 3 * DAY)
        : createdAt,
    };
  });

  for (const order of orderDocuments) {
    await db
      .collection('orders')
      .updateOne(
        { trackingId: order.trackingId },
        { $setOnInsert: order },
        { upsert: true }
      );
  }

  await db.collection('productreviews').updateOne(
    { user: customer._id, product: product._id },
    {
      $setOnInsert: {
        _id: new Types.ObjectId(),
        user: customer._id,
        product: product._id,
        rating: 5,
        title: 'Great quality and fit',
        comment:
          'Demo review for the vendor tutorial. The product presentation and sizing were clear.',
        demoData: true,
        createdAt: new Date(now.getTime() - 18 * DAY),
        updatedAt: new Date(now.getTime() - 18 * DAY),
      },
    },
    { upsert: true }
  );

  await db.collection('coupons').updateOne(
    { code: 'ATHLET10' },
    {
      $set: {
        name: 'ATHLET974 Welcome Offer',
        description: 'Tutorial coupon: 10% off the ATHLET974 demo catalog.',
        discountType: 'percentage',
        value: 10,
        maxDiscountCap: 50,
        totalUses: 100,
        usesPerCustomer: 1,
        minOrder: 100,
        firstOrderOnly: false,
        startsAt: new Date(now.getTime() - 30 * DAY),
        expiresAt: new Date(now.getTime() + 180 * DAY),
        appliesTo: 'all',
        productIds: [],
        categoryIds: [],
        brand: brand._id,
        isActive: true,
        usedCount: 3,
        demoData: true,
        updatedAt: now,
      },
      $setOnInsert: { _id: new Types.ObjectId(), createdAt: now },
    },
    { upsert: true }
  );

  await db.collection('maintenance_runs').updateOne(
    { key: RUN_KEY },
    {
      $set: {
        appliedAt: now,
        vendor: VENDOR_EMAIL,
        customer: CUSTOMER_EMAIL,
        brand: BRAND_NAME,
        trackingIds,
        note: 'Removable tutorial data; no payments, bookings or settlements.',
      },
    },
    { upsert: true }
  );

  console.log(
    JSON.stringify(
      {
        applied: true,
        key: RUN_KEY,
        demoOrders: await db
          .collection('orders')
          .countDocuments({ demoData: true }),
        demoReviews: await db
          .collection('productreviews')
          .countDocuments({ demoData: true }),
        credentialsReset: [VENDOR_EMAIL, CUSTOMER_EMAIL],
      },
      null,
      2
    )
  );
}

main()
  .catch(error => {
    console.error(error instanceof Error ? error.message : error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await mongoose.disconnect();
  });
