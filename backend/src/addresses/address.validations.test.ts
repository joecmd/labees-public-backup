import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  createAddressSchema,
  updateAddressSchema,
} from './address.validations';

const minimalBody = {
  coordinates: { lat: 25.2854, lng: 51.531 },
  label: 'Home',
  phone: '66551889',
};

const fullBody = {
  ...minimalBody,
  city: 'Doha',
  street: 'Al Corniche',
  buildingNumber: '12A',
  floor: '3',
  zone: '25',
  area: 'West Bay',
  fullName: 'Ahmed Ahmed',
};

test('createAddressSchema accepts the short form with only coordinates, label, and phone', () => {
  const parsed = createAddressSchema.parse(minimalBody);

  assert.deepEqual(parsed.coordinates, minimalBody.coordinates);
  assert.equal(parsed.label, 'Home');
  assert.equal(parsed.phone, '66551889');
  assert.equal(parsed.city, undefined);
  assert.equal(parsed.street, undefined);
  assert.equal(parsed.buildingNumber, undefined);
  assert.equal(parsed.zone, undefined);
  assert.equal(parsed.area, undefined);
  assert.equal(parsed.fullName, undefined);
  assert.equal(parsed.isDefault, false);
});

test('createAddressSchema continues to accept a full legacy address', () => {
  const parsed = createAddressSchema.parse({
    ...fullBody,
    apartmentNumber: '4',
    landmarks: 'Near the mosque',
    propertyType: 'apartment',
    district: 'West Bay',
  });

  assert.equal(parsed.coordinates.lat, 25.2854);
  assert.equal(parsed.coordinates.lng, 51.531);
  assert.equal(parsed.zone, '25');
  assert.equal(parsed.propertyType, 'apartment');
  // Optional field defaults intact.
  assert.equal(parsed.isDefault, false);
});

test('createAddressSchema rejects each missing short-form requirement', () => {
  for (const field of ['coordinates', 'label', 'phone']) {
    const body = { ...minimalBody } as Record<string, unknown>;
    delete body[field];
    assert.throws(
      () => createAddressSchema.parse(body),
      error => {
        const e = error as { issues?: Array<{ path?: unknown[] }> };
        assert.ok(Array.isArray(e.issues));
        assert.equal(
          e.issues?.some(issue => issue.path?.[0] === field),
          true
        );
        return true;
      },
      `expected missing ${field} to fail`
    );
  }
});

test('createAddressSchema rejects out-of-range coordinates', () => {
  assert.throws(() =>
    createAddressSchema.parse({
      ...minimalBody,
      coordinates: { lat: 200, lng: 0 },
    })
  );
});

test('createAddressSchema rejects an invalid propertyType', () => {
  assert.throws(() =>
    createAddressSchema.parse({ ...minimalBody, propertyType: 'castle' })
  );
});

test('createAddressSchema accepts a body without floor (floor now optional)', () => {
  const { floor: _omit, ...noFloor } = fullBody;
  const parsed = createAddressSchema.parse(noFloor);
  assert.equal(parsed.floor, undefined);
  assert.equal(parsed.area, 'West Bay');
});

test('updateAddressSchema does not inject isDefault into an unrelated edit', () => {
  const parsed = updateAddressSchema.parse({ floor: '5' });

  assert.equal(parsed.floor, '5');
  assert.equal(parsed.coordinates, undefined);
  assert.equal(parsed.isDefault, undefined);
  assert.equal(
    Object.prototype.hasOwnProperty.call(parsed, 'isDefault'),
    false
  );
});

test('updateAddressSchema preserves an explicitly supplied default status', () => {
  assert.equal(
    updateAddressSchema.parse({ isDefault: false }).isDefault,
    false
  );
  assert.equal(updateAddressSchema.parse({ isDefault: true }).isDefault, true);
});

test('updateAddressSchema accepts blank or null clear values for visible optional fields', () => {
  const blank = updateAddressSchema.parse({
    buildingNumber: '  ',
    floor: '',
    directions: '  ',
  });
  const explicitNull = updateAddressSchema.parse({
    buildingNumber: null,
    floor: null,
    directions: null,
  });

  assert.equal(blank.buildingNumber, '');
  assert.equal(blank.floor, '');
  assert.equal(blank.directions, '');
  assert.equal(explicitNull.buildingNumber, null);
  assert.equal(explicitNull.floor, null);
  assert.equal(explicitNull.directions, null);
});

test('createAddressSchema trims required text and rejects whitespace-only values', () => {
  const parsed = createAddressSchema.parse({
    ...minimalBody,
    label: '  Home  ',
    phone: '  66551889  ',
  });

  assert.equal(parsed.label, 'Home');
  assert.equal(parsed.phone, '66551889');
  assert.throws(() =>
    createAddressSchema.parse({ ...minimalBody, label: '   ' })
  );
  assert.throws(() =>
    createAddressSchema.parse({ ...minimalBody, phone: '      ' })
  );
});

test('createAddressSchema rejects phone numbers shorter than checkout accepts', () => {
  assert.throws(() =>
    createAddressSchema.parse({ ...minimalBody, phone: '1234567' })
  );
});
