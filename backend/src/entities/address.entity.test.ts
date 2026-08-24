import assert from 'node:assert/strict';
import { test } from 'node:test';
import mongoose from 'mongoose';
import { AddressModel } from './address.entity';

test('AddressModel validates a short-form address without legacy detail fields', () => {
  const address = new AddressModel({
    user: new mongoose.Types.ObjectId(),
    coordinates: { lat: 25.2854, lng: 51.531 },
    label: 'Home',
    phone: '66551889',
  });

  assert.equal(address.validateSync(), undefined);
  assert.equal(address.city, undefined);
  assert.equal(address.street, undefined);
  assert.equal(address.buildingNumber, undefined);
});

test('AddressModel keeps pre-map legacy address documents valid', () => {
  const legacyAddress = new AddressModel({
    user: new mongoose.Types.ObjectId(),
    city: 'Doha',
    street: 'Al Corniche',
    buildingNumber: '12A',
  });

  assert.equal(legacyAddress.validateSync(), undefined);
});
