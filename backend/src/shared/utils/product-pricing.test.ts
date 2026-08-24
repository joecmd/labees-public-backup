import assert from 'node:assert/strict';
import { test } from 'node:test';
import { effectiveProductPrice, productDiscountRate } from './product-pricing';

test('products without a valid offer retain their regular price', () => {
  assert.equal(effectiveProductPrice({ originalPrice: 99.95 }), 99.95);
  assert.equal(
    effectiveProductPrice({ originalPrice: 99.95, discount: 0 }),
    99.95
  );
});

test('percentage offers are rounded and apply to variant prices', () => {
  const product = {
    originalPrice: 100,
    discount: 16.667,
    discountType: 'percentage',
  };
  assert.equal(effectiveProductPrice(product), 83.33);
  assert.equal(effectiveProductPrice(product, 125), 104.17);
});

test('legacy fixed discounts become a proportional product rate', () => {
  const product = {
    originalPrice: 200,
    discount: 50,
    discountType: 'fixed',
  };
  assert.equal(productDiscountRate(product), 0.25);
  assert.equal(effectiveProductPrice(product, 300), 225);
});
