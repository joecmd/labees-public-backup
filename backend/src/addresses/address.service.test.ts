import { AddressModel } from '@/entities/address.entity';
import assert from 'node:assert/strict';
import { test } from 'node:test';
import type { UpdateAddressRequest } from './address.models';
import { addressService } from './address.service';
import { updateAddressSchema } from './address.validations';

test('updateAddress leaves default status untouched and unsets cleared fields', async () => {
  const originalFindOneAndUpdate = AddressModel.findOneAndUpdate;
  const addressId = '507f1f77bcf86cd799439011';
  const userId = '507f191e810c19729de860ea';
  const updates: unknown[] = [];

  AddressModel.findOneAndUpdate = ((_filter: unknown, update: unknown) => {
    updates.push(update);
    return {
      lean: async () => ({
        _id: addressId,
        isDefault: true,
        label: 'Home',
        phone: '66551889',
      }),
    };
  }) as typeof AddressModel.findOneAndUpdate;

  try {
    await addressService.updateAddress(
      addressId,
      userId,
      updateAddressSchema.parse({ floor: '5' }) as UpdateAddressRequest
    );
    await addressService.updateAddress(
      addressId,
      userId,
      updateAddressSchema.parse({
        buildingNumber: '  ',
        floor: null,
        directions: '',
      }) as UpdateAddressRequest
    );
  } finally {
    AddressModel.findOneAndUpdate = originalFindOneAndUpdate;
  }

  assert.deepEqual(updates[0], { floor: '5' });
  assert.equal(
    Object.prototype.hasOwnProperty.call(updates[0], 'isDefault'),
    false
  );
  assert.deepEqual(updates[1], {
    $set: {},
    $unset: { buildingNumber: 1, floor: 1, directions: 1 },
  });
});
