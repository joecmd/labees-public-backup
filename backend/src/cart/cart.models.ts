// Made-to-order measurements captured at add-to-cart time (label→value map +
// optional note). Shared by the add-to-cart and cart-item response shapes.
export type MeasurementsPayload = {
  values: Record<string, string>;
  notes?: string;
};

// Request Types
export type AddToCartRequest = {
  productId: string;
  variantIndex?: number;
  quantity: number;
  measurements?: MeasurementsPayload;
};

export type UpdateCartItemRequest = {
  quantity: number;
};

export type CartItemParams = {
  itemId: string;
};

// Response Types
export type CartItemResponse = {
  id: string;
  product: {
    id: string;
    name: string;
    imagePath: string;
  };
  brand: {
    id: string;
    name: string;
  };
  variantIndex?: number;
  variantDetails?: {
    size?: string;
    color?: string;
    colorHex?: string;
  };
  quantity: number;
  unitPrice: number;
  priceAtAdd: number;
  priceChanged: boolean;
  lineTotal: number;
  inStock: boolean;
  availableStock: number;
  measurements?: MeasurementsPayload;
};

export type BrandGroup = {
  brand: {
    id: string;
    name: string;
    imageUrl?: string;
  };
  items: CartItemResponse[];
  subtotal: number;
  shippingCost: number;
  total: number;
  itemCount: number;
};

export type CartResponse = {
  cartId: string;
  brandGroups: BrandGroup[];
  summary: {
    totalBrands: number;
    totalItems: number;
    grandTotal: number;
    priceChangesDetected: boolean;
  };
};

export type CartSummary = {
  totalItems: number;
  grandTotal: number;
};
