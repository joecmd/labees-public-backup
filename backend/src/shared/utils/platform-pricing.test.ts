import assert from 'node:assert/strict';
import test from 'node:test';
import { calculatePlatformPrice } from './platform-pricing';

test('adds the configured shipping fee', () => {
  assert.deepEqual(
    calculatePlatformPrice(100, {
      shippingFee: 20,
    }),
    {
      subtotal: 100,
      shippingCost: 20,
      total: 120,
    }
  );
});

test('waives shipping only when an explicit code grants it', () => {
  assert.equal(
    calculatePlatformPrice(250, {
      shippingFee: 20,
      freeShipping: true,
    }).shippingCost,
    0
  );
});

test('shipping always applies without an explicit waiver', () => {
  assert.equal(
    calculatePlatformPrice(50, {
      shippingFee: 20,
    }).shippingCost,
    20
  );
});

test('rounds all charged amounts to two decimals', () => {
  const quote = calculatePlatformPrice(99.99, {
    shippingFee: 10.005,
  });
  assert.equal(quote.shippingCost, 10.01);
  assert.equal(quote.total, 110);
});
