export const ProductDiscountTypes = {
  PERCENTAGE: 'percentage',
  FIXED: 'fixed',
} as const;

export const ProductVariants = {
  SIZE: 'size',
  COLOR: 'color',
} as const;

export const ProductSizes = {
  S: 'S',
  M: 'M',
  L: 'L',
  XL: 'XL',
  XXL: 'XXL',
} as const;

// Delivery time buckets a vendor can pick on the product form. Object keys can't
// start with a digit, so they are prefixed; the values are what the client sends.
export const ProductDeliveryTimes = {
  RANGE_1_3: '1-3',
  RANGE_4_7: '4-7',
  RANGE_14_21: '14-21',
  CUSTOM: 'custom',
} as const;

export type ProductVariant = {
  // Free text supports category-appropriate options: fashion sizes (S, M,
  // XL), beauty volumes (15 ML, 100 ML), footwear numbers, and vendor-defined
  // sizing without changing the API enum for every category.
  size?: string;
  color?: string;
  /**
   * Hex color code for the variant color (e.g., #FF0000 for red)
   * Omitted for size-only variants.
   */
  colorHex?: string;
  /**
   * Variant-specific price. This overrides the product's originalPrice for this variant.
   * Must be non-negative. Use 0 if the variant should be free.
   */
  price: number;
  /**
   * Available stock for this variant. Defaults to 0 if not specified.
   * Must be non-negative integer.
   */
  stock: number;
  /**
   * Array of image paths/URLs specific to this variant.
   * At least one image is required.
   */
  imagePaths: string[];
};
