import { LocalizedContent } from '@/entities/category.entity';
import { Order, OrderItem } from '@/entities/order.entity';
import { OrderStatusType } from '@/shared/constants/orders';
import {
  BrandOrderBriefResponse,
  BrandOrderDetailedResponse,
  OrderBriefResponse,
  OrderDetailedResponse,
  OrderItemResponse,
} from './order.models';

interface PopulatedOrder
  extends Omit<Order, 'brand' | 'customer' | 'statusHistory'> {
  _id: { toString(): string };
  brand: {
    _id: { toString(): string };
    name: LocalizedContent;
  };
  customer: {
    _id: { toString(): string };
    fullName: string;
    email: string;
    phoneNumber: string;
  };
  statusHistory?: Array<{ status: OrderStatusType; timestamp: Date }>;
}

export class OrderMapper {
  private static getLocalizedName(
    content: LocalizedContent | string,
    locale: string
  ): string {
    if (typeof content === 'string') return content;
    const lang = locale === 'ar' ? 'ar' : 'en';
    return content[lang]?.name || content.en?.name || 'Untitled';
  }

  static toItemResponse(item: OrderItem): OrderItemResponse {
    return {
      product: {
        id: item.product.toString(),
        name: item.productSnapshot.name,
        imagePath: item.productSnapshot.imagePath,
      },
      variantDetails: item.productSnapshot.variantDetails,
      measurements: item.productSnapshot.measurements,
      quantity: item.quantity,
      priceAtPurchase: item.priceAtPurchase,
      lineTotal: item.priceAtPurchase * item.quantity,
    };
  }

  static toBriefResponse(
    order: PopulatedOrder,
    locale: string = 'en'
  ): OrderBriefResponse {
    const previewItem = order.items[0];

    return {
      id: order._id.toString(),
      trackingId: order.trackingId,
      brand: {
        id: order.brand._id.toString(),
        name: this.getLocalizedName(order.brand.name, locale),
      },
      previewItem: this.toItemResponse(previewItem),
      itemCount: order.items.reduce((sum, item) => sum + item.quantity, 0),
      total: order.total,
      status: order.status,
      createdAt: order.createdAt.toISOString(),
    };
  }

  static toDetailedResponse(
    order: PopulatedOrder,
    locale: string = 'en'
  ): OrderDetailedResponse {
    return {
      id: order._id.toString(),
      trackingId: order.trackingId,
      brand: {
        id: order.brand._id.toString(),
        name: this.getLocalizedName(order.brand.name, locale),
      },
      items: order.items.map(item => this.toItemResponse(item)),
      subtotal: order.subtotal,
      shippingCost: order.shippingCost,
      freeShippingCouponCode: order.freeShippingCouponCode,
      total: order.total,
      status: order.status,
      shippingAddress: order.shippingAddress,
      createdAt: order.createdAt.toISOString(),
      timeline: (order.statusHistory ?? []).map(entry => ({
        status: entry.status as OrderStatusType,
        timestamp: entry.timestamp.toISOString(),
      })),
    };
  }

  static toBrandBriefResponse(
    order: PopulatedOrder,
    locale: string = 'en'
  ): BrandOrderBriefResponse {
    return {
      ...this.toBriefResponse(order, locale),
      customer: {
        id: order.customer._id.toString(),
        fullName: order.customer.fullName,
        email: order.customer.email,
      },
    };
  }

  static toBrandDetailedResponse(
    order: PopulatedOrder,
    locale: string = 'en'
  ): BrandOrderDetailedResponse {
    return {
      ...this.toDetailedResponse(order, locale),
      customer: {
        id: order.customer._id.toString(),
        fullName: order.customer.fullName,
        email: order.customer.email,
        phone: order.customer.phoneNumber,
      },
    };
  }
}
