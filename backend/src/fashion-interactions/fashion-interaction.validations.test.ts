import assert from 'node:assert/strict';
import test from 'node:test';
import '@/lib/swagger';
import {
  fashionInteractionBatchSchema,
  fashionInteractionSchema,
} from './fashion-interaction.validations';

test('accepts useful fashion signals without sensitive checkout fields', () => {
  const parsed = fashionInteractionSchema.parse({
    eventType: 'size_select',
    productId: '507f1f77bcf86cd799439011',
    selectedSize: 'EU 39',
    sourceSurface: 'product_detail',
    locale: 'en',
  });
  assert.equal(parsed.selectedSize, 'EU 39');

  assert.equal(
    fashionInteractionSchema.safeParse({
      eventType: 'purchase',
      address: 'private address',
    }).success,
    false
  );
  assert.equal(
    fashionInteractionSchema.safeParse({
      eventType: 'purchase',
      paymentToken: 'secret',
    }).success,
    false
  );
});

test('bounds interaction batches', () => {
  assert.equal(
    fashionInteractionBatchSchema.safeParse({ events: [] }).success,
    false
  );
  assert.equal(
    fashionInteractionBatchSchema.safeParse({
      events: Array.from({ length: 51 }, () => ({ eventType: 'impression' })),
    }).success,
    false
  );
});
