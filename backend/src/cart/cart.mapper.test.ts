import assert from 'node:assert/strict';
import { test } from 'node:test';
import { CartMapper } from './cart.mapper';

function makeCartItem(options: {
  variantIndex?: number;
  quantity: number;
  stock?: number;
  discount?: number;
  discountType?: string;
}) {
  return {
    _id: { toString: () => 'cart-item-1' },
    product: {
      _id: { toString: () => 'product-1' },
      name: { en: { name: 'Bespoke Abaya' } },
      imagePaths: ['/images/abaya.jpg'],
      originalPrice: 300,
      discount: options.discount,
      discountType: options.discountType,
      variants:
        options.variantIndex === undefined
          ? []
          : [
              {
                size: 'M',
                color: 'Black',
                price: 325,
                stock: options.stock ?? 0,
              },
            ],
    },
    brand: {
      _id: { toString: () => 'brand-1' },
      name: { en: { name: 'Najma Collection' } },
    },
    variantIndex: options.variantIndex,
    quantity: options.quantity,
    priceAtAdd:
      (options.variantIndex === undefined ? 300 : 325) *
      (1 - (options.discount ?? 0) / 100),
    addedAt: new Date(),
  };
}

test('variantless base-price cart items remain orderable', () => {
  const response = CartMapper.toCartItemResponse(
    makeCartItem({ quantity: 1 }) as never
  );

  assert.equal(response.inStock, true);
  assert.equal(response.availableStock, Number.MAX_SAFE_INTEGER);
  assert.equal(response.unitPrice, 300);
});

test('percentage offers discount base and variant prices proportionally', () => {
  const base = CartMapper.toCartItemResponse(
    makeCartItem({
      quantity: 1,
      discount: 20,
      discountType: 'percentage',
    }) as never
  );
  const variant = CartMapper.toCartItemResponse(
    makeCartItem({
      variantIndex: 0,
      quantity: 2,
      stock: 3,
      discount: 20,
      discountType: 'percentage',
    }) as never
  );

  assert.equal(base.unitPrice, 240);
  assert.equal(variant.unitPrice, 260);
  assert.equal(variant.lineTotal, 520);
  assert.equal(variant.priceChanged, false);
});

test('variant cart items still respect finite stock', () => {
  const response = CartMapper.toCartItemResponse(
    makeCartItem({ variantIndex: 0, quantity: 2, stock: 1 }) as never
  );

  assert.equal(response.inStock, false);
  assert.equal(response.availableStock, 1);
  assert.equal(response.unitPrice, 325);
});

test('size-only variants remain usable in the cart', () => {
  const item = makeCartItem({ variantIndex: 0, quantity: 1, stock: 2 });
  delete (item.product.variants?.[0] as { color?: string }).color;

  const response = CartMapper.toCartItemResponse(item as never);

  assert.equal(response.variantDetails?.size, 'M');
  assert.equal(response.variantDetails?.color, undefined);
  assert.equal(response.inStock, true);
});
