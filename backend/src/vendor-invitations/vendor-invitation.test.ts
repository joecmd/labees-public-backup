import assert from 'node:assert/strict';
import test from 'node:test';
import {
  getPublicAppUrl,
  normalizePhoneNumber,
} from './vendor-invitation.service';
import {
  claimVendorInvitationSchema,
  createVendorInvitationSchema,
} from './vendor-invitation.validations';

test('normalizes a formatted Qatar phone number', () => {
  assert.equal(normalizePhoneNumber('+974 3145 1604'), '+97431451604');
});

test('uses the branded portal for production invitation links', () => {
  assert.equal(
    getPublicAppUrl({ NODE_ENV: 'production', API_URL: 'https://api.test/' }),
    'https://portal.labees.qa'
  );
});

test('allows a configured public portal origin', () => {
  assert.equal(
    getPublicAppUrl({
      NODE_ENV: 'production',
      API_URL: 'https://api.test',
      PUBLIC_APP_URL: 'https://portal.example.test/',
    }),
    'https://portal.example.test'
  );
});

test('accepts a complete Qatar vendor invitation', () => {
  const result = createVendorInvitationSchema.parse({
    fullName: 'Fareed Wssam',
    email: 'fareedessamaljeldah@gmail.com',
    phoneNumber: '+974 3145 1604',
  });
  assert.equal(result.phoneNumber, '+97431451604');
});

test('requires matching strong activation passwords', () => {
  const result = claimVendorInvitationSchema.safeParse({
    firebaseIdToken: 'x'.repeat(100),
    email: 'fareedessamaljeldah@gmail.com',
    password: 'Temporary1!',
    confirmPassword: 'Different1!',
  });
  assert.equal(result.success, false);
});
