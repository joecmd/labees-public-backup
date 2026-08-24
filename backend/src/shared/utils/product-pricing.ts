export type ProductPricing = {
  originalPrice: number;
  discount?: number;
  discountType?: string;
};

export function roundMoney(value: number): number {
  return Math.round((value + Number.EPSILON) * 100) / 100;
}

export function productDiscountRate(product: ProductPricing): number {
  const discount = Number(product.discount ?? 0);
  const originalPrice = Number(product.originalPrice);

  if (!Number.isFinite(discount) || discount <= 0) return 0;

  if (product.discountType === 'percentage') {
    return Math.min(discount / 100, 1);
  }

  // Legacy fixed-discount records remain compatible. Converting the fixed
  // amount to a product-level rate also applies the same saving to variants.
  if (
    product.discountType === 'fixed' &&
    Number.isFinite(originalPrice) &&
    originalPrice > 0
  ) {
    return Math.min(discount / originalPrice, 1);
  }

  return 0;
}

export function effectiveProductPrice(
  product: ProductPricing,
  regularPrice: number = product.originalPrice
): number {
  const price = Number(regularPrice);
  if (!Number.isFinite(price) || price < 0) return 0;
  return roundMoney(price * (1 - productDiscountRate(product)));
}
