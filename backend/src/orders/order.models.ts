import { OrderStatusType } from '@/shared/constants/orders';

// Request Types
export type OrderListQuery = {
  page?: number;
  limit?: number;
  status?: OrderStatusType;
  search?: string;
  sort?: string;
};

export type OrderParams = {
  orderId: string;
};

export type BrandOrderParams = {
  brandId: string;
  orderId: string;
};

export type UpdateOrderStatusRequest = {
  status: OrderStatusType;
};

export type DeclineOrderRequest = {
  reason?: string;
  comments?: string;
};

// Response Types
export type OrderItemResponse = {
  product: {
    id: string;
    name: string;
    imagePath: string;
  };
  variantDetails?: {
    size?: string;
    color?: string;
    colorHex?: string;
  };
  // Made-to-order measurements snapshotted at checkout (label→value + note).
  measurements?: {
    values: Record<string, string>;
    notes?: string;
  };
  quantity: number;
  priceAtPurchase: number;
  lineTotal: number;
};

export type OrderBriefResponse = {
  id: string;
  trackingId: string;
  brand: {
    id: string;
    name: string;
  };
  previewItem: OrderItemResponse;
  itemCount: number;
  total: number;
  status: OrderStatusType;
  createdAt: string;
};

export type OrderDetailedResponse = {
  id: string;
  trackingId: string;
  brand: {
    id: string;
    name: string;
  };
  items: OrderItemResponse[];
  subtotal: number;
  shippingCost: number;
  freeShippingCouponCode?: string;
  total: number;
  status: OrderStatusType;
  shippingAddress: {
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
  };
  createdAt: string;
  timeline?: Array<{ status: OrderStatusType; timestamp: string }>;
};

export type OrderTrackingResponse = {
  orderId: string;
  trackingId: string;
  status: OrderStatusType;
  timeline: Array<{ status: OrderStatusType; timestamp: string }>;
  delivery?: {
    provider: 'mock' | 'shipbee';
    bookingStatus: 'booking' | 'booked' | 'failed' | 'uncertain';
    providerStatus?: string;
    pickup?: {
      coordinates: { lat: number; lng: number };
      address: string;
    };
    dropoff?: { coordinates: { lat: number; lng: number } };
    driver?: {
      name?: string;
      phone?: string;
      profilePicture?: string;
      location?: { lat: number; lng: number };
      locationUpdatedAt?: string;
    };
    expectedDeliveryAt?: string;
    lastError?: string;
  };
};

export type OrderListResponse = {
  orders: OrderBriefResponse[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
};

export type BrandOrderBriefResponse = OrderBriefResponse & {
  customer: {
    id: string;
    fullName: string;
    email: string;
  };
};

export type BrandOrderDetailedResponse = OrderDetailedResponse & {
  customer: {
    id: string;
    fullName: string;
    email: string;
    phone: string;
  };
};
