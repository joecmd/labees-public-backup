import { ShippingAddress } from '@/entities/order.entity';
import { OrderDetailedResponse } from '@/orders/order.models';

// Request Types
export type CheckoutRequest = {
  brandId: string;
  shippingAddress: ShippingAddress;
  acceptPriceChanges?: boolean;
  couponCode?: string;
};

export type CheckoutQuoteRequest = {
  brandId: string;
  couponCode?: string;
};

// Response Types
export type CheckoutResponse = {
  order: OrderDetailedResponse;
  cartUpdated: {
    remainingItems: number;
    remainingBrands: number;
  };
};

export type PriceChangedItem = {
  itemId: string;
  productId: string;
  productName: string;
  previousPrice: number;
  currentPrice: number;
};

export type OutOfStockItem = {
  itemId: string;
  productId: string;
  productName: string;
  requestedQuantity: number;
  availableStock: number;
};
