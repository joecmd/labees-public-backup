import assert from 'node:assert/strict';
import { test } from 'node:test';
import { checkoutSchema } from './checkout.validations';

const shortAddressCheckout = {
  brandId: '507f1f77bcf86cd799439011',
  shippingAddress: {
    fullName: 'Yousef Soliman',
    street: 'Home, Building 12, Floor 3',
    city: 'Doha',
    postalCode: '00000',
    country: 'QA',
    phone: '66551889',
    coordinates: { lat: 25.2854, lng: 51.531 },
    buildingNumber: '12',
    floor: '3',
    label: 'Home',
    landmarks: 'Blue door',
  },
};

test('checkoutSchema accepts a short-address snapshot without zone', () => {
  const parsed = checkoutSchema.parse(shortAddressCheckout);

  assert.equal(parsed.shippingAddress.zone, undefined);
  assert.equal(parsed.shippingAddress.phone, '66551889');
  assert.deepEqual(parsed.shippingAddress.coordinates, {
    lat: 25.2854,
    lng: 51.531,
  });
});

test('checkoutSchema treats a null coupon from older clients as unused', () => {
  const parsed = checkoutSchema.parse({
    ...shortAddressCheckout,
    couponCode: null,
  });

  assert.equal(parsed.couponCode, undefined);
});

test('checkoutSchema still requires delivery coordinates', () => {
  const shippingAddress = { ...shortAddressCheckout.shippingAddress } as Record<
    string,
    unknown
  >;
  delete shippingAddress.coordinates;

  assert.throws(
    () => checkoutSchema.parse({ ...shortAddressCheckout, shippingAddress }),
    error => {
      const e = error as { issues?: Array<{ path?: unknown[] }> };
      assert.equal(
        e.issues?.some(
          issue =>
            issue.path?.[0] === 'shippingAddress' &&
            issue.path?.[1] === 'coordinates'
        ),
        true
      );
      return true;
    }
  );
});

test('checkoutSchema rejects phone numbers shorter than a Qatar local number', () => {
  assert.throws(() =>
    checkoutSchema.parse({
      ...shortAddressCheckout,
      shippingAddress: {
        ...shortAddressCheckout.shippingAddress,
        phone: '1234567',
      },
    })
  );
});
