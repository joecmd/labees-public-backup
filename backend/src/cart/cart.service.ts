import { ProductModel } from '@/entities/product.entity';
import { Types } from 'mongoose';
import { effectiveProductPrice } from '@/shared/utils/product-pricing';
import { CartItem, CartItemMeasurements, CartModel } from './cart.entity';

class CartService {
  /**
   * Get user's cart with populated product and brand data
   */
  async getCart(customerId: string) {
    const cart = await CartModel.findOne({ customer: customerId })
      .populate('items.product')
      .populate('items.brand');
    return cart;
  }

  /**
   * Add item to cart (or increase quantity if exists)
   */
  async addItem(
    customerId: string,
    productId: string,
    quantity: number,
    variantIndex?: number,
    measurements?: CartItemMeasurements
  ) {
    const product = await ProductModel.findById(productId).populate('brand');
    if (!product) {
      throw Object.assign(new Error('Product not found'), { statusCode: 404 });
    }

    // Made-to-order products require measurements for every declared field.
    if (product.madeToOrder) {
      const required = product.measurementFields ?? [];
      const provided = measurements?.values ?? {};
      const missing = required.filter(
        f => !provided[f] || String(provided[f]).trim().length === 0
      );
      if (missing.length > 0) {
        throw Object.assign(
          new Error(`Missing measurements: ${missing.join(', ')}`),
          { statusCode: 400 }
        );
      }
    }

    // Get price (variant or base)
    const regularPrice =
      variantIndex !== undefined
        ? product.variants?.[variantIndex]?.price
        : product.originalPrice;

    if (regularPrice === undefined) {
      throw Object.assign(new Error('Invalid variant'), { statusCode: 400 });
    }
    const price = effectiveProductPrice(product, regularPrice);

    // Check stock for variants or explicitly inventory-tracked base products.
    if (variantIndex !== undefined) {
      const stock = product.variants?.[variantIndex]?.stock ?? 0;
      if (stock < quantity) {
        throw Object.assign(new Error('Insufficient stock'), {
          statusCode: 409,
        });
      }
    } else if (product.inventoryTracked === true) {
      const stock = product.stock ?? 0;
      if (stock < quantity) {
        throw Object.assign(new Error('Insufficient stock'), {
          statusCode: 409,
        });
      }
    }

    // Find or create cart
    let cart = await CartModel.findOne({ customer: customerId });
    if (!cart) {
      cart = new CartModel({ customer: customerId, items: [] });
    }

    // Made-to-order items are never merged with an existing line: two orders of
    // the same product may carry different measurements, so each stays distinct.
    const isMadeToOrder = product.madeToOrder === true;

    // Check if item already exists (same product + variant). Skipped for
    // made-to-order items so their measurements are never overwritten/merged.
    const existingIndex = isMadeToOrder
      ? -1
      : cart.items.findIndex(
          item =>
            item.product.toString() === productId &&
            item.variantIndex === variantIndex
        );

    if (existingIndex >= 0) {
      // Validate total quantity against stock
      if (variantIndex !== undefined) {
        const stock = product.variants?.[variantIndex]?.stock ?? 0;
        const newQuantity = cart.items[existingIndex].quantity + quantity;
        if (stock < newQuantity) {
          throw Object.assign(new Error('Insufficient stock'), {
            statusCode: 409,
          });
        }
      } else if (product.inventoryTracked === true) {
        const stock = product.stock ?? 0;
        const newQuantity = cart.items[existingIndex].quantity + quantity;
        if (stock < newQuantity) {
          throw Object.assign(new Error('Insufficient stock'), {
            statusCode: 409,
          });
        }
      }
      cart.items[existingIndex].quantity += quantity;
    } else {
      cart.items.push({
        _id: new Types.ObjectId(),
        product: new Types.ObjectId(productId),
        brand: (product.brand as { _id: Types.ObjectId })._id,
        variantIndex,
        quantity,
        priceAtAdd: price,
        measurements: isMadeToOrder ? measurements : undefined,
        addedAt: new Date(),
      } as CartItem);
    }

    await cart.save();

    // Return populated cart
    return this.getCart(customerId);
  }

  /**
   * Merge a guest's local cart into the authenticated user's cart (Stage 2.5).
   * Reuses addItem so quantities sum on duplicates and stock is validated. Each
   * item is best-effort: one that fails (e.g. out of stock / gone) is skipped
   * and reported, so a single bad line never aborts the whole merge.
   */
  async mergeGuestCart(
    customerId: string,
    items: Array<{
      productId: string;
      quantity: number;
      variantIndex?: number;
      measurements?: CartItemMeasurements;
    }>
  ) {
    const skipped: Array<{ productId: string; reason: string }> = [];
    for (const it of items) {
      try {
        await this.addItem(
          customerId,
          it.productId,
          it.quantity,
          it.variantIndex,
          it.measurements
        );
      } catch (e) {
        skipped.push({
          productId: it.productId,
          reason: e instanceof Error ? e.message : 'Unknown error',
        });
      }
    }
    const cart = await this.getCart(customerId);
    return { cart, skipped };
  }

  /**
   * Update quantity of a cart item
   */
  async updateItemQuantity(
    customerId: string,
    itemId: string,
    quantity: number
  ) {
    const cart = await CartModel.findOne({ customer: customerId });
    if (!cart) {
      throw Object.assign(new Error('Cart not found'), { statusCode: 404 });
    }

    const item = cart.items.find(i => i._id.toString() === itemId);
    if (!item) {
      throw Object.assign(new Error('Item not found in cart'), {
        statusCode: 404,
      });
    }

    // Validate stock for variants or explicitly inventory-tracked base products.
    const product = await ProductModel.findById(item.product);
    if (!product) {
      throw Object.assign(new Error('Product not found'), {
        statusCode: 404,
      });
    }
    const stock =
      item.variantIndex !== undefined
        ? (product.variants?.[item.variantIndex]?.stock ?? 0)
        : (product.stock ?? 0);
    const shouldCheckStock =
      item.variantIndex !== undefined || product.inventoryTracked === true;
    if (shouldCheckStock && stock < quantity) {
      throw Object.assign(new Error('Insufficient stock'), {
        statusCode: 409,
      });
    }

    item.quantity = quantity;
    await cart.save();

    return this.getCart(customerId);
  }

  /**
   * Remove item from cart
   */
  async removeItem(customerId: string, itemId: string) {
    const cart = await CartModel.findOneAndUpdate(
      { customer: customerId },
      { $pull: { items: { _id: itemId } } },
      { new: true }
    )
      .populate('items.product')
      .populate('items.brand');

    return cart;
  }

  /**
   * Clear entire cart
   */
  async clearCart(customerId: string) {
    await CartModel.deleteOne({ customer: customerId });
    return true;
  }
}

export const cartService = new CartService();
