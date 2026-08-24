import assert from 'node:assert/strict';
import test from 'node:test';
import { submitVendorApplicationSchema } from './vendor-application.validations';

const base = {
  fullName: 'Qatar Designer',
  email: 'designer@example.com',
  phoneNumber: '+974 3145 1604',
  licenseNumber: 'CR-123',
  firebaseIdToken: 'x'.repeat(120),
  password: 'StrongPass1!',
  confirmPassword: 'StrongPass1!',
};

test('accepts an email-verified designer application', () => {
  const parsed = submitVendorApplicationSchema.safeParse({
    ...base,
    verificationMethod: 'email',
  });
  assert.equal(parsed.success, true);
  if (parsed.success) assert.equal(parsed.data.phoneNumber, '+97431451604');
});

test('accepts an SMS-verified designer application', () => {
  const parsed = submitVendorApplicationSchema.safeParse({
    ...base,
    verificationMethod: 'phone',
  });
  assert.equal(parsed.success, true);
});

test('requires a contact phone for every designer account', () => {
  const parsed = submitVendorApplicationSchema.safeParse({
    ...base,
    phoneNumber: undefined,
    verificationMethod: 'email',
  });
  assert.equal(parsed.success, false);
});

test('rejects mismatched application passwords', () => {
  const parsed = submitVendorApplicationSchema.safeParse({
    ...base,
    verificationMethod: 'email',
    confirmPassword: 'DifferentPass1!',
  });
  assert.equal(parsed.success, false);
});
