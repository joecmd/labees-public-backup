import { LocalizedContent } from '@/entities/category.entity';
import { effectiveProductPrice } from '@/shared/utils/product-pricing';
import { Cart, CartItem } from './cart.entity';
import {
  BrandGroup,
  CartItemResponse,
  CartResponse,
  CartSummary,
} from './cart.models';
import {
  calculatePlatformPrice,
  PlatformPricingSettings,
} from '@/shared/utils/platform-pricing';

interface PopulatedCartItem extends Omit<CartItem, 'product' | 'brand'> {
  product: {
    _id: { toString(): string };
    name: LocalizedContent;
    imagePaths: string[];
    originalPrice: number;
    discount?: number;
    discountType?: string;
    stock?: number;
    inventoryTracked?: boolean;
    variants?: Array<{
      size?: string;
      color?: string;
      colorHex?: string;
      price: number;
      stock: number;
    }>;
  };
  brand: {
    _id: { toString(): string };
    name: LocalizedContent;
    imageUrl?: string;
  };
}

interface PopulatedCart extends Omit<Cart, 'items'> {
  _id: { toString(): string };
  items: PopulatedCartItem[];
}

export class CartMapper {
  /**
   * Get localized content based on language preference
   */
  private static getLocalizedContent(
    content: LocalizedContent | string,
    language: string
  ): string {
    if (typeof content === 'string') return content;
    const lang = language === 'ar' ? 'ar' : 'en';
    return content[lang]?.name || content.en?.name || 'Untitled';
  }

  /**
   * Transform cart item to response format
   */
  static toCartItemResponse(
    item: PopulatedCartItem,
    locale: string = 'en'
  ): CartItemResponse {
    const product = item.product;
    const variant =
      item.variantIndex !== undefined
        ? product.variants?.[item.variantIndex]
        : undefined;

    const currentPrice = effectiveProductPrice(
      product,
      variant?.price ?? product.originalPrice
    );
    // Variant stock is always finite. A variantless product is finite only
    // when the vendor explicitly enabled base inventory; legacy products that
    // never had a stock field remain unlimited.
    const availableStock =
      item.variantIndex !== undefined
        ? (variant?.stock ?? 0)
        : product.inventoryTracked === true
          ? (product.stock ?? 0)
          : Number.MAX_SAFE_INTEGER;

    return {
      id: item._id.toString(),
      product: {
        id: product._id.toString(),
        name: this.getLocalizedContent(product.name, locale),
        imagePath: product.imagePaths[0] || '',
      },
      brand: {
        id: item.brand._id.toString(),
        name: this.getLocalizedContent(item.brand.name, locale),
      },
      variantIndex: item.variantIndex,
      variantDetails: variant
        ? {
            size: variant.size,
            color: variant.color,
            colorHex: variant.colorHex,
          }
        : undefined,
      quantity: item.quantity,
      unitPrice: currentPrice,
      priceAtAdd: item.priceAtAdd,
      priceChanged: Math.abs(currentPrice - item.priceAtAdd) > 0.01,
      lineTotal: currentPrice * item.quantity,
      inStock: availableStock >= item.quantity,
      availableStock,
      measurements: item.measurements
        ? {
            values: item.measurements.values,
            notes: item.measurements.notes,
          }
        : undefined,
    };
  }

  /**
   * Group cart items by brand and transform to response
   */
  static toGroupedResponse(
    cart: PopulatedCart,
    locale: string = 'en',
    settings: PlatformPricingSettings = {
      shippingFee: 0,
    }
  ): CartResponse {
    const brandGroupsMap = new Map<string, BrandGroup>();
    let grandTotal = 0;
    let totalItems = 0;
    let priceChangesDetected = false;

    for (const item of cart.items) {
      const brandId = item.brand._id.toString();
      const itemResponse = this.toCartItemResponse(item, locale);

      if (itemResponse.priceChanged) {
        priceChangesDetected = true;
      }

      if (!brandGroupsMap.has(brandId)) {
        brandGroupsMap.set(brandId, {
          brand: {
            id: brandId,
            name: this.getLocalizedContent(item.brand.name, locale),
            imageUrl: item.brand.imageUrl,
          },
          items: [],
          subtotal: 0,
          shippingCost: 0,
          total: 0,
          itemCount: 0,
        });
      }

      const group = brandGroupsMap.get(brandId)!;
      group.items.push(itemResponse);
      group.subtotal += itemResponse.lineTotal;
      group.itemCount += itemResponse.quantity;

      totalItems += itemResponse.quantity;
    }

    for (const group of brandGroupsMap.values()) {
      const quote = calculatePlatformPrice(group.subtotal, settings);
      group.shippingCost = quote.shippingCost;
      group.total = quote.total;
      grandTotal += quote.total;
    }

    return {
      cartId: cart._id.toString(),
      brandGroups: Array.from(brandGroupsMap.values()),
      summary: {
        totalBrands: brandGroupsMap.size,
        totalItems,
        grandTotal,
        priceChangesDetected,
      },
    };
  }

  /**
   * Transform cart to simple summary (for add/update responses)
   */
  static toSummary(cart: PopulatedCart): CartSummary {
    let totalItems = 0;
    let grandTotal = 0;

    for (const item of cart.items) {
      const variant =
        item.variantIndex !== undefined
          ? item.product.variants?.[item.variantIndex]
          : undefined;
      const price = effectiveProductPrice(
        item.product,
        variant?.price ?? item.product.originalPrice
      );

      totalItems += item.quantity;
      grandTotal += price * item.quantity;
    }

    return { totalItems, grandTotal };
  }
}
