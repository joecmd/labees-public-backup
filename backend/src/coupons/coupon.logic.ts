import { CouponCartLine } from './coupon.models';

export function targetingSelectionError(
  appliesTo: string,
  productIds: string[],
  categoryIds: string[]
): string | null {
  if (appliesTo === 'products' && productIds.length === 0) {
    return 'Select at least one product';
  }
  if (appliesTo === 'categories' && categoryIds.length === 0) {
    return 'Select at least one category';
  }
  return null;
}

export function eligibleCouponSubtotal(options: {
  appliesTo: string;
  couponBrandId: string;
  productIds: string[];
  categoryIds: string[];
  cartLines: CouponCartLine[];
}): number {
  const products = new Set(options.productIds);
  const categories = new Set(options.categoryIds);
  return options.cartLines
    .filter(line => !line.brandId || line.brandId === options.couponBrandId)
    .filter(line => {
      if (options.appliesTo === 'products') {
        return products.has(line.productId);
      }
      if (options.appliesTo === 'categories') {
        return categories.has(line.categoryId);
      }
      return true;
    })
    .reduce((total, line) => total + line.unitPrice * line.quantity, 0);
}

export function couponDiscountAmount(options: {
  discountType: string;
  value: number;
  eligibleSubtotal: number;
  maxDiscountCap?: number | null;
}): number {
  let discount =
    options.discountType === 'percentage'
      ? (options.eligibleSubtotal * options.value) / 100
      : options.value;
  if (options.maxDiscountCap && discount > options.maxDiscountCap) {
    discount = options.maxDiscountCap;
  }
  return (
    Math.round(
      Math.min(Math.max(discount, 0), options.eligibleSubtotal) * 100
    ) / 100
  );
}
