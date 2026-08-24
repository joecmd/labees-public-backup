import assert from 'node:assert/strict';
import test from 'node:test';
import { productVariantSchema } from './product.validations';

const baseVariant = {
  color: 'White',
  colorHex: '#FFFDF5',
  price: 220,
  stock: 10,
  imagePaths: ['https://example.com/eye-cream.jpg'],
};

test('product variants accept beauty volume options', () => {
  const parsed = productVariantSchema.safeParse({
    ...baseVariant,
    size: '15 ML',
  });

  assert.equal(parsed.success, true);
});

test('product variants still accept fashion sizes', () => {
  const parsed = productVariantSchema.safeParse({
    ...baseVariant,
    size: 'XL',
  });

  assert.equal(parsed.success, true);
});

test('product variants reject blank size or volume', () => {
  const parsed = productVariantSchema.safeParse({
    ...baseVariant,
    size: '   ',
  });

  assert.equal(parsed.success, false);
});

test('product variants accept shoe sizes without a color', () => {
  const parsed = productVariantSchema.safeParse({
    size: '43',
    price: 220,
    stock: 10,
    imagePaths: ['https://example.com/shoe.jpg'],
  });

  assert.equal(parsed.success, true);
  if (parsed.success) {
    assert.equal(parsed.data.color, undefined);
    assert.equal(parsed.data.colorHex, undefined);
  }
});

test('product variants accept colors without a size', () => {
  const parsed = productVariantSchema.safeParse({
    color: 'Navy',
    colorHex: '#1B3B6F',
    price: 220,
    stock: 10,
    imagePaths: ['https://example.com/bag.jpg'],
  });

  assert.equal(parsed.success, true);
});

test('product variants reject an option with neither size nor color', () => {
  const parsed = productVariantSchema.safeParse({
    price: 220,
    stock: 10,
    imagePaths: ['https://example.com/product.jpg'],
  });

  assert.equal(parsed.success, false);
});
