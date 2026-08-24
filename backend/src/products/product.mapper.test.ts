import assert from 'node:assert/strict';
import test from 'node:test';
import { Types } from 'mongoose';
import { ProductMapper } from './product.mapper';

const product = {
  _id: new Types.ObjectId(),
  name: {
    en: { name: 'Running Shoes', description: 'Running Shoes' },
    ar: { name: 'حذاء جري', description: 'حذاء جري' },
  },
  description: {
    en: { name: 'Lightweight shoes', description: 'Lightweight shoes' },
    ar: { name: 'حذاء خفيف', description: 'حذاء خفيف' },
  },
  originalPrice: 250,
  imagePaths: ['https://example.com/shoe.jpg'],
  variants: [],
  category: {
    _id: new Types.ObjectId(),
    slug: 'running-shoes',
    content: {
      en: { name: 'Running Shoes' },
      ar: { name: 'أحذية الجري' },
    },
  },
  brand: {
    _id: new Types.ObjectId(),
    name: {
      en: { name: 'ATHLET974' },
      ar: { name: 'أثليت 974' },
    },
  },
  createdAt: new Date(),
  updatedAt: new Date(),
} as never;

test('unlocalized product detail preserves English and Arabic fields', () => {
  const result = ProductMapper.toDetailedResponse(product, 'ar', false);

  assert.equal(typeof result.name, 'object');
  assert.equal(
    (result.name as { en: { name: string } }).en.name,
    'Running Shoes'
  );
  assert.equal((result.name as { ar: { name: string } }).ar.name, 'حذاء جري');
  assert.equal(
    (result.description as { en: { name: string } }).en.name,
    'Lightweight shoes'
  );
  assert.equal(
    (result.description as { ar: { name: string } }).ar.name,
    'حذاء خفيف'
  );
});

test('localized product detail still returns the requested shopper language', () => {
  const result = ProductMapper.toDetailedResponse(product, 'ar', true);

  assert.equal(result.name, 'حذاء جري');
  assert.equal(result.description, 'حذاء خفيف');
});
