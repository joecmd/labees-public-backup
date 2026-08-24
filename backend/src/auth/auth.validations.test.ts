import assert from 'node:assert/strict';
import { test } from 'node:test';
import { changePasswordSchema, registerPhoneSchema } from './auth.validations';

test('changePasswordSchema accepts currentPassword and newPassword only', () => {
  const parsed = changePasswordSchema.parse({
    currentPassword: 'CurrentPass123!',
    newPassword: 'NewPass123!',
  });

  assert.equal(parsed.currentPassword, 'CurrentPass123!');
  assert.equal(parsed.newPassword, 'NewPass123!');
});

test('changePasswordSchema rejects same current and new passwords', () => {
  assert.throws(
    () =>
      changePasswordSchema.parse({
        currentPassword: 'SamePass123!',
        newPassword: 'SamePass123!',
      }),
    error => {
      const e = error as { issues?: Array<{ message?: string }> };
      assert.ok(Array.isArray(e.issues));
      assert.equal(
        e.issues?.some(
          issue =>
            issue.message ===
            'New password must be different from current password'
        ),
        true
      );
      return true;
    }
  );
});

test('registerPhoneSchema accepts a verified Qatar customer profile', () => {
  const result = registerPhoneSchema.safeParse({
    firstName: 'Aisha',
    lastName: 'Al Thani',
    email: 'aisha@example.com',
    phoneNumber: '+97455555555',
    password: 'StrongPass1!',
    confirmPassword: 'StrongPass1!',
    firebaseIdToken: 'x'.repeat(120),
  });
  assert.equal(result.success, true);
});

test('registerPhoneSchema requires matching passwords and a Qatar phone', () => {
  const result = registerPhoneSchema.safeParse({
    firstName: 'Aisha',
    lastName: 'Al Thani',
    email: 'aisha@example.com',
    phoneNumber: '+12025550123',
    password: 'StrongPass1!',
    confirmPassword: 'DifferentPass1!',
    firebaseIdToken: 'x'.repeat(120),
  });
  assert.equal(result.success, false);
});
