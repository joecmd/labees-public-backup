import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  couponDiscountAmount,
  eligibleCouponSubtotal,
  targetingSelectionError,
} from './coupon.logic';

const lines = [
  {
    productId: 'p1',
    categoryId: 'c1',
    brandId: 'brand-a',
    unitPrice: 100,
    quantity: 2,
  },
  {
    productId: 'p2',
    categoryId: 'c2',
    brandId: 'brand-a',
    unitPrice: 50,
    quantity: 1,
  },
  {
    productId: 'p3',
    categoryId: 'c1',
    brandId: 'brand-b',
    unitPrice: 999,
    quantity: 1,
  },
];

test('eligible subtotal supports all, products, categories, and mixed carts', () => {
  const base = {
    couponBrandId: 'brand-a',
    productIds: ['p2'],
    categoryIds: ['c1'],
    cartLines: lines,
  };
  assert.equal(eligibleCouponSubtotal({ ...base, appliesTo: 'all' }), 250);
  assert.equal(eligibleCouponSubtotal({ ...base, appliesTo: 'products' }), 50);
  assert.equal(
    eligibleCouponSubtotal({ ...base, appliesTo: 'categories' }),
    200
  );
});

test('percentage coupons honor caps and fixed coupons never exceed eligibility', () => {
  assert.equal(
    couponDiscountAmount({
      discountType: 'percentage',
      value: 50,
      eligibleSubtotal: 200,
      maxDiscountCap: 60,
    }),
    60
  );
  assert.equal(
    couponDiscountAmount({
      discountType: 'fixed',
      value: 100,
      eligibleSubtotal: 40,
    }),
    40
  );
});

test('targeted coupon creation rejects empty selections', () => {
  assert.equal(
    targetingSelectionError('products', [], []),
    'Select at least one product'
  );
  assert.equal(
    targetingSelectionError('categories', [], []),
    'Select at least one category'
  );
  assert.equal(targetingSelectionError('all', [], []), null);
});
