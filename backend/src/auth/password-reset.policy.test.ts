import assert from 'node:assert/strict';
import test from 'node:test';
import {
  OTP_MAX_ATTEMPTS,
  generateOtp,
  generateResetToken,
  hashRecoverySecret,
  isExpired,
} from './password-reset.policy';

test('password reset codes are six unpredictable numeric digits', () => {
  const codes = new Set(Array.from({ length: 30 }, generateOtp));
  assert.ok([...codes].every(code => /^\d{6}$/.test(code)));
  assert.ok(codes.size > 1);
});

test('recovery secrets are stored as hashes, never raw values', () => {
  const token = generateResetToken();
  const hash = hashRecoverySecret(token);
  assert.notEqual(hash, token);
  assert.equal(hash, hashRecoverySecret(token));
  assert.equal(hash.length, 64);
});

test('expiry and attempt policy is bounded', () => {
  const now = new Date('2026-07-16T12:00:00Z');
  assert.equal(isExpired(new Date('2026-07-16T11:59:59Z'), now), true);
  assert.equal(isExpired(new Date('2026-07-16T12:00:01Z'), now), false);
  assert.equal(OTP_MAX_ATTEMPTS, 5);
});
