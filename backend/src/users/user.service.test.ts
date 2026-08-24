import assert from 'node:assert/strict';
import { test } from 'node:test';
import { UserModel } from '@/entities/user.entity';
import { Types } from 'mongoose';
import { userService } from './user.service';

const originalFindById = UserModel.findById;
const originalFindByIdAndUpdate = UserModel.findByIdAndUpdate;

function restoreAllMocks() {
  (UserModel as { findById: typeof UserModel.findById }).findById =
    originalFindById;
  (
    UserModel as {
      findByIdAndUpdate: typeof UserModel.findByIdAndUpdate;
    }
  ).findByIdAndUpdate = originalFindByIdAndUpdate;
}

function withRestoredMocks(fn: () => Promise<void>) {
  return async () => {
    try {
      await fn();
    } finally {
      restoreAllMocks();
    }
  };
}

function makeUser(overrides: Record<string, unknown> = {}) {
  return {
    _id: new Types.ObjectId(),
    id: new Types.ObjectId().toString(),
    fullName: 'John Doe',
    email: 'john@example.com',
    phoneNumber: '+20123456789',
    gender: 'male',
    dob: new Date('1990-01-15T00:00:00.000Z'),
    avatarUrl: 'https://cdn.labees.com/avatars/john.jpg',
    role: 'customer',
    createdAt: new Date('2026-01-01T10:00:00.000Z'),
    updatedAt: new Date('2026-01-02T10:00:00.000Z'),
    ...overrides,
  };
}

function makeSelectResult<T>(value: T) {
  return {
    select: async () => value,
  };
}

test(
  'getUserProfile returns avatarUrl and includes role in response payload',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();

    (UserModel as { findById: (...args: unknown[]) => unknown }).findById =
      () => makeSelectResult(makeUser({ id: userId }));

    const result = await userService.getUserProfile(userId);

    assert.equal(result.user.id, userId);
    assert.equal(
      result.user.avatarUrl,
      'https://cdn.labees.com/avatars/john.jpg'
    );
    assert.equal(
      'role' in (result.user as unknown as Record<string, unknown>),
      true
    );
    assert.equal(result.user.role, 'customer');
  })
);

test(
  'updateUserInfo returns avatarUrl and includes role in response payload',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();

    (
      UserModel as {
        findByIdAndUpdate: (...args: unknown[]) => unknown;
      }
    ).findByIdAndUpdate = () =>
      makeSelectResult(
        makeUser({
          id: userId,
          fullName: 'Updated Name',
          avatarUrl: 'https://cdn.labees.com/avatars/updated.jpg',
        })
      );

    const result = await userService.updateUserInfo(userId, {
      fullName: 'Updated Name',
      avatarUrl: 'https://cdn.labees.com/avatars/updated.jpg',
    });

    assert.equal(result.user.fullName, 'Updated Name');
    assert.equal(
      result.user.avatarUrl,
      'https://cdn.labees.com/avatars/updated.jpg'
    );
    assert.equal(
      'role' in (result.user as unknown as Record<string, unknown>),
      true
    );
    assert.equal(result.user.role, 'customer');
  })
);
