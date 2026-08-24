import crypto from 'crypto';
import mongoose from 'mongoose';
import { OrderStatus, OrderStatusType } from '../shared/constants/orders';

// Order Item interface
export interface OrderItem {
  product: mongoose.Types.ObjectId;
  variantIndex?: number;
  quantity: number;
  priceAtPurchase: number;
  productSnapshot: {
    name: string;
    imagePath: string;
    variantDetails?: {
      size?: string;
      color?: string;
      colorHex?: string;
    };
    // Made-to-order measurements captured at checkout (label→value + note).
    measurements?: {
      values: Record<string, string>;
      notes?: string;
    };
  };
}

// Shipping Address interface
export interface ShippingAddress {
  fullName: string;
  street: string;
  city: string;
  postalCode: string;
  country: string;
  phone: string;
  coordinates?: { lat: number; lng: number };
  zone?: string;
  buildingNumber?: string;
  floor?: string;
  apartmentNumber?: string;
  landmarks?: string;
  district?: string;
  label?: string;
}

export type OrderAdminNote = {
  text: string;
  admin: mongoose.Types.ObjectId;
  createdAt: Date;
};

export type DeliveryAddressSnapshot = {
  country: string;
  city: string;
  street: string;
  buildingNumber?: string;
  floor?: string;
  apartmentNumber?: string;
  zone?: string;
  landmarks?: string;
  district?: string;
  label?: string;
  coordinates: { lat: number; lng: number };
};

export type OrderDelivery = {
  provider: 'mock' | 'shipbee';
  bookingStatus: 'booking' | 'booked' | 'failed' | 'uncertain';
  clientStopId: string;
  providerOrderId?: string;
  providerOrderNo?: number;
  providerStatus?: string;
  bookingAttemptedAt?: Date;
  bookedAt?: Date;
  expectedDeliveryAt?: Date;
  pickup?: DeliveryAddressSnapshot;
  driver?: {
    name?: string;
    phone?: string;
    profilePicture?: string;
    location?: { lat: number; lng: number };
    locationUpdatedAt?: Date;
  };
  lastPolledAt?: Date;
  lastError?: string;
};

// Order interface
export interface Order {
  id: string;
  trackingId: string;
  brand: mongoose.Types.ObjectId;
  customer: mongoose.Types.ObjectId;
  items: OrderItem[];
  subtotal: number;
  shippingCost: number;
  freeShippingCouponCode?: string;
  // Coupon discount subtracted from the total (0 when none / free-shipping-only
  // coupon). The applied code — for any coupon type — is stored in
  // freeShippingCouponCode.
  discount?: number;
  total: number;
  status: OrderStatusType;
  statusHistory: Array<{ status: OrderStatusType; timestamp: Date }>;
  estimatedDeliveryDate?: Date;
  adminNotes: OrderAdminNote[];
  // Set once, when the order first transitions to `delivered`. Revenue/sales
  // analytics recognise revenue on completion, so they filter and bucket by
  // this timestamp (not `createdAt`). Absent until the order is delivered.
  deliveredAt?: Date;
  // Commission snapshot. `commissionRate` is copied from the brand at order
  // CREATION so later plan changes never rewrite history. `commissionAmount`
  // (subtotal * rate) and `vendorPayout` (subtotal - commission; shipping
  // excluded) are computed once, when the order first reaches `delivered`.
  commissionRate?: number;
  commissionAmount?: number;
  vendorPayout?: number;
  shippingAddress: ShippingAddress;
  delivery?: OrderDelivery;
  cancellationReason?: string;
  cancellationComments?: string;
  createdAt: Date;
  updatedAt: Date;
}

// Order Item Schema
const orderItemSchema = new mongoose.Schema<OrderItem>(
  {
    product: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Product',
      required: true,
    },
    variantIndex: { type: Number },
    quantity: { type: Number, required: true, min: 1 },
    priceAtPurchase: { type: Number, required: true },
    productSnapshot: {
      name: { type: String, required: true },
      imagePath: { type: String, required: true },
      variantDetails: {
        size: { type: String },
        color: { type: String },
        colorHex: { type: String },
      },
      measurements: {
        values: { type: mongoose.Schema.Types.Mixed },
        notes: { type: String, trim: true },
      },
    },
  },
  { _id: false }
);

// Shipping Address Schema
const shippingAddressSchema = new mongoose.Schema<ShippingAddress>(
  {
    fullName: { type: String, required: true },
    street: { type: String, required: true },
    city: { type: String, required: true },
    postalCode: { type: String, required: true },
    country: { type: String, required: true },
    phone: { type: String, required: true },
    coordinates: {
      type: new mongoose.Schema(
        {
          lat: { type: Number },
          lng: { type: Number },
        },
        { _id: false }
      ),
    },
    zone: { type: String, trim: true },
    buildingNumber: { type: String, trim: true },
    floor: { type: String, trim: true },
    apartmentNumber: { type: String, trim: true },
    landmarks: { type: String, trim: true },
    district: { type: String, trim: true },
    label: { type: String, trim: true },
  },
  { _id: false }
);

const deliveryAddressSnapshotSchema =
  new mongoose.Schema<DeliveryAddressSnapshot>(
    {
      country: { type: String, required: true },
      city: { type: String, required: true },
      street: { type: String, required: true },
      buildingNumber: { type: String, trim: true },
      floor: { type: String, trim: true },
      apartmentNumber: { type: String, trim: true },
      zone: { type: String, trim: true },
      landmarks: { type: String, trim: true },
      district: { type: String, trim: true },
      label: { type: String, trim: true },
      coordinates: {
        type: new mongoose.Schema(
          {
            lat: { type: Number, required: true },
            lng: { type: Number, required: true },
          },
          { _id: false }
        ),
        required: true,
      },
    },
    { _id: false }
  );

const orderDeliverySchema = new mongoose.Schema<OrderDelivery>(
  {
    provider: { type: String, enum: ['mock', 'shipbee'], required: true },
    bookingStatus: {
      type: String,
      enum: ['booking', 'booked', 'failed', 'uncertain'],
      required: true,
    },
    clientStopId: { type: String, required: true },
    providerOrderId: { type: String },
    providerOrderNo: { type: Number },
    providerStatus: { type: String },
    bookingAttemptedAt: { type: Date },
    bookedAt: { type: Date },
    expectedDeliveryAt: { type: Date },
    pickup: { type: deliveryAddressSnapshotSchema },
    driver: {
      type: new mongoose.Schema(
        {
          name: { type: String },
          phone: { type: String },
          profilePicture: { type: String },
          location: {
            type: new mongoose.Schema(
              {
                lat: { type: Number },
                lng: { type: Number },
              },
              { _id: false }
            ),
          },
          locationUpdatedAt: { type: Date },
        },
        { _id: false }
      ),
    },
    lastPolledAt: { type: Date },
    lastError: { type: String, maxlength: 1000 },
  },
  { _id: false }
);

// Order Schema
const orderSchema = new mongoose.Schema<Order>(
  {
    trackingId: { type: String, unique: true },
    brand: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Brand',
      required: true,
    },
    customer: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    items: {
      type: [orderItemSchema],
      required: true,
      validate: [
        (v: OrderItem[]) => v.length > 0,
        'Order must have at least one item',
      ],
    },
    subtotal: { type: Number, required: true },
    shippingCost: { type: Number, required: true, default: 0 },
    freeShippingCouponCode: { type: String, trim: true, uppercase: true },
    discount: { type: Number, default: 0 },
    total: { type: Number, required: true },
    status: {
      type: String,
      enum: Object.values(OrderStatus),
      default: OrderStatus.PENDING,
    },
    estimatedDeliveryDate: { type: Date },
    adminNotes: {
      type: [
        new mongoose.Schema<OrderAdminNote>(
          {
            text: { type: String, required: true, trim: true, maxlength: 1000 },
            admin: {
              type: mongoose.Schema.Types.ObjectId,
              ref: 'User',
              required: true,
            },
            createdAt: { type: Date, required: true, default: Date.now },
          },
          { _id: false }
        ),
      ],
      default: [],
    },
    deliveredAt: { type: Date },
    commissionRate: { type: Number },
    commissionAmount: { type: Number },
    vendorPayout: { type: Number },
    shippingAddress: {
      type: shippingAddressSchema,
      required: true,
    },
    delivery: { type: orderDeliverySchema },
    cancellationReason: { type: String },
    cancellationComments: { type: String },
    statusHistory: [
      {
        status: { type: String, enum: Object.values(OrderStatus) },
        timestamp: { type: Date },
        _id: false,
      },
    ],
  },
  { timestamps: true }
);

// Generate tracking ID and record status history before save
orderSchema.pre('save', function (next) {
  if (!this.trackingId) {
    const date = new Date().toISOString().slice(2, 10).replace(/-/g, '');
    const random = crypto.randomBytes(3).toString('hex').toUpperCase();
    this.trackingId = `ORD-${date}-${random}`;
  }

  if (this.isNew) {
    this.statusHistory = [{ status: this.status, timestamp: new Date() }];
  } else if (this.isModified('status')) {
    this.statusHistory.push({ status: this.status, timestamp: new Date() });
  }

  // Stamp the delivery time the first time the order reaches `delivered` —
  // whether via a status transition or created directly as delivered (seeds).
  // Revenue analytics recognise revenue on completion and key off this field.
  if (
    (this.isNew || this.isModified('status')) &&
    this.status === OrderStatus.DELIVERED &&
    !this.deliveredAt
  ) {
    this.deliveredAt = new Date();

    // Snapshot commission on completion. Uses the rate copied onto the order at
    // creation (from the brand's plan) so it never re-reads a since-changed
    // plan. Commission is on the product subtotal only — shipping is excluded
    // (platform keeps shipping, not the vendor). Computed once, alongside the
    // deliveredAt stamp; covers system/mock, admin-forced, and seed paths.
    if (this.commissionRate != null && this.commissionAmount == null) {
      this.commissionAmount = Number(
        (this.subtotal * this.commissionRate).toFixed(2)
      );
      this.vendorPayout = Number(
        (this.subtotal - this.commissionAmount).toFixed(2)
      );
    }
  } else if (
    this.isModified('status') &&
    this.status !== OrderStatus.DELIVERED &&
    this.deliveredAt
  ) {
    // Admin moved the order BACK out of `delivered`. Clear the delivery stamp
    // and commission snapshot so it stops counting as recognised revenue; if it
    // returns to `delivered` later, the block above re-stamps everything fresh.
    this.deliveredAt = undefined;
    this.commissionAmount = undefined;
    this.vendorPayout = undefined;
  }

  next();
});

// Indexes
orderSchema.index({ customer: 1, createdAt: -1 });
orderSchema.index({ brand: 1, createdAt: -1 });
orderSchema.index({ status: 1 });
orderSchema.index({ status: 1, 'delivery.bookingStatus': 1 });
orderSchema.index({ trackingId: 1 }, { unique: true });
// Revenue analytics filter/sort delivered orders by delivery time.
orderSchema.index({ brand: 1, deliveredAt: -1 });

export const OrderModel = mongoose.model<Order>('Order', orderSchema);
