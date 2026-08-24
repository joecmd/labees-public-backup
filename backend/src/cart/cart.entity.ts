import mongoose from 'mongoose';

// Made-to-order measurements captured at add-to-cart time. `values` maps each
// of the product's declared measurement-field labels to what the shopper typed
// (kept as strings — cm values, sizes, etc.); `notes` is an optional free-text.
export interface CartItemMeasurements {
  values: Record<string, string>;
  notes?: string;
}

export interface CartItem {
  _id: mongoose.Types.ObjectId;
  product: mongoose.Types.ObjectId;
  brand: mongoose.Types.ObjectId;
  variantIndex?: number;
  quantity: number;
  priceAtAdd: number;
  measurements?: CartItemMeasurements;
  addedAt: Date;
}

export interface Cart {
  id: string;
  customer: mongoose.Types.ObjectId;
  items: CartItem[];
  createdAt: Date;
  updatedAt: Date;
}

const cartItemSchema = new mongoose.Schema<CartItem>({
  product: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Product',
    required: true,
  },
  brand: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Brand',
    required: true,
  },
  variantIndex: { type: Number },
  quantity: { type: Number, required: true, min: 1 },
  priceAtAdd: { type: Number, required: true },
  // Free-form label→value map (dynamic keys) so it's stored as Mixed.
  measurements: {
    type: new mongoose.Schema<CartItemMeasurements>(
      {
        values: { type: mongoose.Schema.Types.Mixed, default: {} },
        notes: { type: String, trim: true },
      },
      { _id: false }
    ),
  },
  addedAt: { type: Date, default: Date.now },
});

const cartSchema = new mongoose.Schema<Cart>(
  {
    customer: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      unique: true,
    },
    items: [cartItemSchema],
  },
  { timestamps: true }
);

cartSchema.index({ customer: 1 }, { unique: true });

export const CartModel = mongoose.model<Cart>('Cart', cartSchema);
