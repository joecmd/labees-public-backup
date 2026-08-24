import { test } from 'node:test';
import assert from 'node:assert/strict';
import { Types } from 'mongoose';
import { NotificationModel, NotificationSectionType } from '@/entities';
import { UserModel } from '@/entities/user.entity';
import { DEFAULT_NOTIFICATION_SETTINGS } from '@/shared/constants/notifications';
import { notificationService } from './notification.service';

const originalUserExists = UserModel.exists;
const originalUserFindById = UserModel.findById;
const originalUserUpdateOne = UserModel.updateOne;

const originalNotificationAggregate = NotificationModel.aggregate;
const originalNotificationFind = NotificationModel.find;
const originalNotificationFindOne = NotificationModel.findOne;
const originalNotificationCountDocuments = NotificationModel.countDocuments;
const originalNotificationUpdateMany = NotificationModel.updateMany;

function restoreAllMocks() {
  (UserModel as { exists: typeof UserModel.exists }).exists =
    originalUserExists;
  (UserModel as { findById: typeof UserModel.findById }).findById =
    originalUserFindById;
  (UserModel as { updateOne: typeof UserModel.updateOne }).updateOne =
    originalUserUpdateOne;

  (
    NotificationModel as { aggregate: typeof NotificationModel.aggregate }
  ).aggregate = originalNotificationAggregate;
  (NotificationModel as { find: typeof NotificationModel.find }).find =
    originalNotificationFind;
  (NotificationModel as { findOne: typeof NotificationModel.findOne }).findOne =
    originalNotificationFindOne;
  (
    NotificationModel as {
      countDocuments: typeof NotificationModel.countDocuments;
    }
  ).countDocuments = originalNotificationCountDocuments;
  (
    NotificationModel as { updateMany: typeof NotificationModel.updateMany }
  ).updateMany = originalNotificationUpdateMany;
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

function makeFindChain<T>(items: T[]) {
  return {
    sort: () => ({
      limit: () => ({
        lean: async () => items,
      }),
      lean: async () => items,
    }),
  };
}

function makeNotification(overrides: Record<string, unknown> = {}) {
  return {
    _id: new Types.ObjectId(),
    id: new Types.ObjectId().toString(),
    user: new Types.ObjectId(),
    sectionType: NotificationSectionType.FOLLOWED_BRANDS,
    title: 'Flash Sale',
    body: 'Up to 40% off selected items',
    cta: {
      label: 'Shop Now',
      targetType: 'brand',
      targetId: 'brand_abc',
    },
    imageUrl: 'https://cdn.labees.com/notifs/notif_1.jpg',
    isRead: false,
    createdAt: new Date('2026-03-01T10:00:00.000Z'),
    updatedAt: new Date('2026-03-01T10:00:00.000Z'),
    ...overrides,
  };
}

test(
  'listNotifications groups by section and returns unread notifications',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();

    (UserModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: userId });

    (
      NotificationModel as { aggregate: (...args: unknown[]) => unknown }
    ).aggregate = async () => [
      { _id: NotificationSectionType.FOLLOWED_BRANDS, count: 2 },
      { _id: NotificationSectionType.SYSTEM_UPDATES, count: 1 },
    ];

    (NotificationModel as { find: (...args: unknown[]) => unknown }).find = (
      query: unknown
    ) => {
      const parsed = query as Record<string, unknown>;

      if (parsed.sectionType === NotificationSectionType.FOLLOWED_BRANDS) {
        return makeFindChain([
          makeNotification({
            sectionType: NotificationSectionType.FOLLOWED_BRANDS,
          }),
        ]);
      }

      return makeFindChain([
        makeNotification({
          sectionType: NotificationSectionType.SYSTEM_UPDATES,
          cta: {
            label: 'Track Order',
            targetType: 'order',
            targetId: 'order_1',
          },
        }),
      ]);
    };

    const result = await notificationService.listNotifications(userId);

    assert.equal(result.isSuccess, true);
    const data = result.getValue();
    assert.equal(data.totalUnreadCount, 3);
    assert.equal(data.sections.length, 2);
    assert.equal(data.sections[0].unreadCount, 2);
    assert.equal(data.sections[1].unreadCount, 1);
    assert.equal(data.sections[0].notifications[0].badge, 'New');
  })
);

test(
  'listNotifications falls back to latest 3 read when section has no unread',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();

    (UserModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: userId });

    (
      NotificationModel as { aggregate: (...args: unknown[]) => unknown }
    ).aggregate = async () => [];

    (NotificationModel as { find: (...args: unknown[]) => unknown }).find =
      () =>
        makeFindChain([
          makeNotification({ isRead: true }),
          makeNotification({ isRead: true }),
          makeNotification({ isRead: true }),
        ]);

    const result = await notificationService.listNotifications(userId);

    assert.equal(result.isSuccess, true);
    const data = result.getValue();
    assert.equal(data.totalUnreadCount, 0);
    assert.equal(data.sections[0].notifications.length, 3);
    assert.equal(data.sections[0].notifications[0].badge, 'Read');
  })
);

test(
  'getUnreadCount returns badge count',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();

    (UserModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: userId });

    (
      NotificationModel as {
        countDocuments: (...args: unknown[]) => unknown;
      }
    ).countDocuments = async () => 7;

    const result = await notificationService.getUnreadCount(userId);

    assert.equal(result.isSuccess, true);
    assert.deepEqual(result.getValue(), { count: 7 });
  })
);

test(
  'markAsRead updates unread notification',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    let saved = false;

    (UserModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: userId });

    (
      NotificationModel as { findOne: (...args: unknown[]) => unknown }
    ).findOne = async () => ({
      ...makeNotification({ isRead: false }),
      save: async () => {
        saved = true;
      },
    });

    const result = await notificationService.markAsRead(
      userId,
      new Types.ObjectId().toString()
    );

    assert.equal(result.isSuccess, true);
    assert.equal(saved, true);
  })
);

test(
  'markAsRead returns 404 when notification does not exist',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();

    (UserModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: userId });

    (
      NotificationModel as { findOne: (...args: unknown[]) => unknown }
    ).findOne = async () => null;

    const result = await notificationService.markAsRead(
      userId,
      new Types.ObjectId().toString()
    );

    assert.equal(result.isSuccess, false);
    assert.equal(result.statusCode, 404);
    assert.equal(result.error, 'Notification not found');
  })
);

test(
  'markAllAsRead bulk-updates notifications',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    let updateCalled = false;

    (UserModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: userId });

    (
      NotificationModel as { updateMany: (...args: unknown[]) => unknown }
    ).updateMany = async () => {
      updateCalled = true;
      return { modifiedCount: 3 };
    };

    const result = await notificationService.markAllAsRead(userId);

    assert.equal(result.isSuccess, true);
    assert.equal(updateCalled, true);
  })
);

test(
  'getSettings returns merged defaults and user settings',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();

    (UserModel as { findById: (...args: unknown[]) => unknown }).findById =
      () => ({
        select: () => ({
          lean: async () => ({
            notificationSettings: {
              general: false,
              orderUpdates: true,
            },
          }),
        }),
      });

    const result = await notificationService.getSettings(userId);

    assert.equal(result.isSuccess, true);
    assert.deepEqual(result.getValue().settings, {
      ...DEFAULT_NOTIFICATION_SETTINGS,
      general: false,
      orderUpdates: true,
    });
  })
);

test(
  'updateSettings applies partial updates and returns merged values',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    let persisted: Record<string, unknown> | null = null;

    (UserModel as { findById: (...args: unknown[]) => unknown }).findById =
      () => ({
        select: () => ({
          lean: async () => ({
            notificationSettings: {
              general: true,
              orderUpdates: true,
              newProductAlerts: true,
              deliveryUpdates: false,
            },
          }),
        }),
      });

    (UserModel as { updateOne: (...args: unknown[]) => unknown }).updateOne =
      async (_query: unknown, update: unknown) => {
        persisted = update as Record<string, unknown>;
        return { acknowledged: true };
      };

    const result = await notificationService.updateSettings(userId, {
      deliveryUpdates: true,
    });

    assert.equal(result.isSuccess, true);
    assert.deepEqual(result.getValue().settings, {
      general: true,
      orderUpdates: true,
      newProductAlerts: true,
      deliveryUpdates: true,
    });
    assert.deepEqual(persisted, {
      $set: {
        notificationSettings: {
          general: true,
          orderUpdates: true,
          newProductAlerts: true,
          deliveryUpdates: true,
        },
      },
    });
  })
);
