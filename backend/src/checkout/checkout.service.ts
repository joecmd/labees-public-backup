import { CartModel } from '@/cart/cart.entity';
import { BrandModel } from '@/entities/brand.entity';
import {
  OrderItem,
  OrderModel,
  ShippingAddress,
} from '@/entities/order.entity';
import { ProductModel } from '@/entities/product.entity';
import { NotificationCtaTargetType } from '@/entities/notification.entity';
import { notificationService } from '@/notifications/notification.service';
import { DEFAULT_COMMISSION_RATE } from '@/shared/constants/commission';
import { OrderStatus } from '@/shared/constants/orders';
import { Types } from 'mongoose';
import { OutOfStockItem, PriceChangedItem } from './checkout.models';
import { effectiveProductPrice } from '@/shared/utils/product-pricing';
import { SystemSettingsModel } from '@/entities/system-settings.entity';
import { calculatePlatformPrice } from '@/shared/utils/platform-pricing';
import { couponService } from '@/coupons/coupon.service';
import { CouponModel } from '@/entities/coupon.entity';

type ShippingCouponLine = {
  productId: string;
  categoryId: string;
  brandId: string;
  unitPrice: number;
  quantity: number;
};

class CheckoutService {
  private async calculateShippingQuote(
    subtotal: number,
    lines: ShippingCouponLine[],
    couponCode?: string,
    customerId?: string
  ) {
    const settings = await SystemSettingsModel.findOne({ key: 'platform' })
      .select({ shippingFee: 1 })
      .lean<{ shippingFee: number } | null>();
    let freeShipping = false;
    let discount = 0;
    let normalizedCode: string | undefined;

    if (couponCode?.trim()) {
      normalizedCode = couponCode.trim().toUpperCase();
      const validation = await couponService.validate(
        normalizedCode,
        subtotal,
        lines.map(line => line.productId),
        lines,
        customerId
      );
      if (!validation.valid) {
        throw Object.assign(
          new Error(validation.reason ?? 'Invalid coupon code'),
          { statusCode: 422, code: 'INVALID_COUPON' }
        );
      }
      // Any valid coupon applies: free-shipping zeroes the shipping fee,
      // percentage/fixed coupons subtract a discount from the total.
      freeShipping = validation.freeShipping;
      discount = validation.discountAmount;
    }

    const base = calculatePlatformPrice(subtotal, {
      shippingFee: settings?.shippingFee ?? 0,
      freeShipping,
    });
    // Clamp the discount to the order value so total never goes negative.
    const appliedDiscount = Math.min(
      Math.max(0, Number(discount.toFixed(2))),
      base.total
    );
    // Keep the code whenever a coupon actually did something (free shipping or a
    // real discount) so it's persisted on the order and re-shown to the user.
    const applied = freeShipping || appliedDiscount > 0;

    return {
      ...base,
      discount: appliedDiscount,
      total: Number((base.total - appliedDiscount).toFixed(2)),
      freeShipping,
      couponCode: applied ? normalizedCode : undefined,
    };
  }

  async quote(customerId: string, brandId: string, couponCode?: string) {
    const cart = await CartModel.findOne({ customer: customerId });
    if (!cart || cart.items.length === 0) {
      throw Object.assign(new Error('Cart is empty'), { statusCode: 400 });
    }
    const brandItems = cart.items.filter(
      item => item.brand.toString() === brandId
    );
    if (brandItems.length === 0) {
      throw Object.assign(new Error('No cart items found for this brand'), {
        statusCode: 400,
      });
    }

    const products = await ProductModel.find({
      _id: { $in: brandItems.map(item => item.product) },
    });
    const productsById = new Map(
      products.map(product => [product.id, product])
    );
    let subtotal = 0;
    const lines: ShippingCouponLine[] = [];
    for (const item of brandItems) {
      const product = productsById.get(item.product.toString());
      if (!product) {
        throw Object.assign(new Error('Product not found'), {
          statusCode: 400,
        });
      }
      const variant =
        item.variantIndex === undefined
          ? undefined
          : product.variants?.[item.variantIndex];
      const unitPrice = effectiveProductPrice(
        product,
        variant?.price ?? product.originalPrice
      );
      subtotal += unitPrice * item.quantity;
      lines.push({
        productId: product.id,
        categoryId: product.category.toString(),
        brandId,
        unitPrice,
        quantity: item.quantity,
      });
    }

    return this.calculateShippingQuote(subtotal, lines, couponCode, customerId);
  }

  /**
   * Process checkout for a specific brand from the user's cart
   */
  async checkout(
    customerId: string,
    brandId: string,
    shippingAddress: ShippingAddress,
    acceptPriceChanges: boolean = false,
    locale: string = 'en',
    couponCode?: string
  ) {
    // 1. Get user's cart
    const cart = await CartModel.findOne({ customer: customerId }).populate(
      'items.product'
    );

    if (!cart || cart.items.length === 0) {
      throw Object.assign(new Error('Cart is empty'), {
        statusCode: 400,
        code: 'EMPTY_CART',
      });
    }

    // 2. Filter items for the specified brand
    const brandItems = cart.items.filter(
      item => item.brand.toString() === brandId
    );

    if (brandItems.length === 0) {
      throw Object.assign(new Error('No cart items found for this brand'), {
        statusCode: 400,
        code: 'NO_ITEMS_FOR_BRAND',
      });
    }

    // 3. Validate stock and prices
    const priceChangedItems: PriceChangedItem[] = [];
    const outOfStockItems: OutOfStockItem[] = [];
    const orderItems: OrderItem[] = [];
    const couponLines: ShippingCouponLine[] = [];
    let subtotal = 0;

    for (const cartItem of brandItems) {
      const product = await ProductModel.findById(cartItem.product);
      if (!product) {
        throw Object.assign(new Error('Product not found'), {
          statusCode: 400,
        });
      }

      const variant =
        cartItem.variantIndex !== undefined
          ? product.variants?.[cartItem.variantIndex]
          : undefined;

      const currentPrice = effectiveProductPrice(
        product,
        variant?.price ?? product.originalPrice
      );
      const availableStock =
        cartItem.variantIndex !== undefined
          ? (variant?.stock ?? 0)
          : (product.stock ?? 0);
      const stockIsTracked =
        cartItem.variantIndex !== undefined || product.inventoryTracked === true;
      const lang = locale === 'ar' ? 'ar' : 'en';
      const productName =
        product.name[lang]?.name || product.name.en?.name || 'Product';

      // Check price change
      if (Math.abs(currentPrice - cartItem.priceAtAdd) > 0.01) {
        priceChangedItems.push({
          itemId: cartItem._id.toString(),
          productId: product.id,
          productName,
          previousPrice: cartItem.priceAtAdd,
          currentPrice,
        });
      }

      // Legacy variantless products remain unlimited. New products can opt into
      // finite base stock with inventoryTracked.
      if (stockIsTracked && availableStock < cartItem.quantity) {
        outOfStockItems.push({
          itemId: cartItem._id.toString(),
          productId: product.id,
          productName,
          requestedQuantity: cartItem.quantity,
          availableStock,
        });
      }

      // Prepare order item
      orderItems.push({
        product: new Types.ObjectId(product.id),
        variantIndex: cartItem.variantIndex,
        quantity: cartItem.quantity,
        priceAtPurchase: currentPrice,
        productSnapshot: {
          name: productName,
          imagePath: variant?.imagePaths?.[0] || product.imagePaths[0] || '',
          variantDetails: variant
            ? {
                size: variant.size,
                color: variant.color,
                colorHex: variant.colorHex,
              }
            : undefined,
          // Carry the made-to-order measurements onto the immutable order
          // snapshot so the vendor sees exactly what the customer submitted.
          measurements: cartItem.measurements
            ? {
                values: cartItem.measurements.values,
                notes: cartItem.measurements.notes,
              }
            : undefined,
        },
      });

      couponLines.push({
        productId: product.id,
        categoryId: product.category.toString(),
        brandId,
        unitPrice: currentPrice,
        quantity: cartItem.quantity,
      });

      subtotal += currentPrice * cartItem.quantity;
    }

    // 4. Handle validation errors
    if (outOfStockItems.length > 0) {
      throw Object.assign(new Error('Some items are out of stock'), {
        statusCode: 409,
        code: 'INSUFFICIENT_STOCK',
        details: { outOfStockItems },
      });
    }

    if (priceChangedItems.length > 0 && !acceptPriceChanges) {
      throw Object.assign(new Error('Some item prices have changed'), {
        statusCode: 409,
        code: 'PRICE_CHANGED',
        details: { changedItems: priceChangedItems },
      });
    }

    // 5. Create order
    const quote = await this.calculateShippingQuote(
      subtotal,
      couponLines,
      couponCode,
      customerId
    );

    // Snapshot the brand's current commission rate onto the order so payout is
    // computed against the rate in effect NOW, even if the plan changes later.
    const brand = await BrandModel.findById(brandId)
      .select({ commissionRate: 1, owner: 1 })
      .lean<{ commissionRate?: number; owner?: unknown } | null>();
    const commissionRate = brand?.commissionRate ?? DEFAULT_COMMISSION_RATE;

    const order = new OrderModel({
      brand: new Types.ObjectId(brandId),
      customer: new Types.ObjectId(customerId),
      items: orderItems,
      subtotal: quote.subtotal,
      shippingCost: quote.shippingCost,
      freeShippingCouponCode: quote.couponCode,
      discount: quote.discount,
      total: quote.total,
      status: OrderStatus.PENDING,
      shippingAddress,
      commissionRate,
    });

    await order.save();

    if (quote.couponCode) {
      await CouponModel.updateOne(
        { code: quote.couponCode },
        { $inc: { usedCount: 1 } }
      );
    }

    // 5b. Notify the vendor (brand owner) of the new order — in-app now; also
    // pushes once the vendor registers a device token. Best-effort.
    if (brand?.owner) {
      try {
        // Checkout must not wait on an external push provider. The in-app/FCM
        // notification is explicitly best-effort and handles its own errors;
        // detaching it also prevents an FCM stall from leaving Place Order
        // spinning after the order has already been saved.
        void notificationService
          .createNotification({
            userId: String(brand.owner),
            title: 'New order received',
            body: `You have a new order (${order.trackingId}). Review and accept it.`,
            cta: {
              label: 'View order',
              targetType: NotificationCtaTargetType.ORDER,
              targetId: order.id,
            },
            data: { type: 'new_order', orderId: order.id },
          })
          .catch(() => undefined);
      } catch {
        // ignore — notification must never break checkout
      }
    }

    // 6. Decrement stock for variant items
    for (const cartItem of brandItems) {
      if (cartItem.variantIndex !== undefined) {
        await ProductModel.findByIdAndUpdate(cartItem.product, {
          $inc: {
            [`variants.${cartItem.variantIndex}.stock`]: -cartItem.quantity,
          },
        });
      } else {
        const product = await ProductModel.findById(cartItem.product).select(
          'inventoryTracked'
        );
        if (product?.inventoryTracked === true) {
          await ProductModel.findByIdAndUpdate(cartItem.product, {
            $inc: { stock: -cartItem.quantity },
          });
        }
      }
    }

    // 7. Remove checked-out items from cart
    const brandItemIds = brandItems.map(item => item._id);
    await CartModel.findByIdAndUpdate(cart._id, {
      $pull: { items: { _id: { $in: brandItemIds } } },
    });

    // 8. Get updated cart info
    const updatedCart = await CartModel.findById(cart._id);
    const remainingItems = updatedCart?.items.length || 0;
    const remainingBrands = new Set(
      updatedCart?.items.map(item => item.brand.toString())
    ).size;

    // 9. Return order with populated brand
    const populatedOrder = await OrderModel.findById(order._id).populate(
      'brand',
      'name'
    );

    return {
      order: populatedOrder,
      cartUpdated: {
        remainingItems,
        remainingBrands,
      },
    };
  }
}

export const checkoutService = new CheckoutService();
