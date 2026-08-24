import {
  Notification,
  NotificationCtaTargetType,
  NotificationCtaTargetTypeValue,
  NotificationModel,
  NotificationSectionType,
  NotificationSectionTypeValue,
} from '@/entities/notification.entity';
import { UserModel } from '@/entities/user.entity';
import { logInfo } from '@/lib/logger';
import { fcmSender } from './fcm.service';
import {
  DEFAULT_NOTIFICATION_SETTINGS,
  NotificationSectionValue,
  NotificationSettings,
} from '@/shared/constants/notifications';
import { Result } from '@/shared/kernal/result.type';
import { Types } from 'mongoose';
import { NotificationMapper } from './notification.mapper';
import {
  NotificationsListResponse,
  NotificationSettingsResponse,
  UnreadCountResponse,
  UpdateNotificationSettingsRequest,
} from './notification.models';

const FALLBACK_SECTION_ORDER: NotificationSectionValue[] = [
  NotificationSectionType.FOLLOWED_BRANDS,
  NotificationSectionType.SYSTEM_UPDATES,
];

type UserSettingsProjection = {
  notificationSettings?: NotificationSettings;
};

type SectionUnreadAggregation = {
  _id: NotificationSectionValue;
  count: number;
};

export class NotificationService {
  private async getUserSettings(
    userId: string
  ): Promise<NotificationSettings | null> {
    const user = await UserModel.findById(userId)
      .select({ notificationSettings: 1 })
      .lean<UserSettingsProjection | null>();

    if (!user) return null;

    return {
      ...DEFAULT_NOTIFICATION_SETTINGS,
      ...(user.notificationSettings ?? {}),
    };
  }

  private async getUnreadCountBySection(
    userId: string
  ): Promise<Map<NotificationSectionValue, number>> {
    const aggregation =
      await NotificationModel.aggregate<SectionUnreadAggregation>([
        {
          $match: {
            user: new Types.ObjectId(userId),
            isRead: false,
          },
        },
        {
          $group: {
            _id: '$sectionType',
            count: { $sum: 1 },
          },
        },
      ]);

    const unreadMap = new Map<NotificationSectionValue, number>();
    for (const row of aggregation) {
      unreadMap.set(row._id, row.count);
    }

    return unreadMap;
  }

  private async getSectionNotifications(
    userId: string,
    sectionType: NotificationSectionValue,
    unreadCount: number
  ): Promise<Notification[]> {
    if (unreadCount > 0) {
      return NotificationModel.find({
        user: userId,
        sectionType,
        isRead: false,
      })
        .sort({ createdAt: -1 })
        .lean<Notification[]>();
    }

    return NotificationModel.find({
      user: userId,
      sectionType,
      isRead: true,
    })
      .sort({ createdAt: -1 })
      .limit(3)
      .lean<Notification[]>();
  }

  async listNotifications(
    userId: string
  ): Promise<Result<NotificationsListResponse>> {
    try {
      const userExists = await UserModel.exists({ _id: userId });
      if (!userExists) return Result.fail('User not found', 404);

      const unreadCountBySection = await this.getUnreadCountBySection(userId);

      const sections = await Promise.all(
        FALLBACK_SECTION_ORDER.map(async sectionType => {
          const unreadCount = unreadCountBySection.get(sectionType) ?? 0;
          const notifications = await this.getSectionNotifications(
            userId,
            sectionType,
            unreadCount
          );

          return NotificationMapper.toSection(
            sectionType,
            unreadCount,
            notifications
          );
        })
      );

      const totalUnreadCount = sections.reduce(
        (sum, section) => sum + section.unreadCount,
        0
      );

      return Result.ok({
        totalUnreadCount,
        sections,
      });
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      return Result.fail(errorMessage, 500);
    }
  }

  async getUnreadCount(userId: string): Promise<Result<UnreadCountResponse>> {
    try {
      const userExists = await UserModel.exists({ _id: userId });
      if (!userExists) return Result.fail('User not found', 404);

      const count = await NotificationModel.countDocuments({
        user: userId,
        isRead: false,
      });

      return Result.ok({ count });
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      return Result.fail(errorMessage, 500);
    }
  }

  async markAsRead(
    userId: string,
    notificationId: string
  ): Promise<Result<null>> {
    try {
      const userExists = await UserModel.exists({ _id: userId });
      if (!userExists) return Result.fail('User not found', 404);

      const notification = await NotificationModel.findOne({
        _id: notificationId,
        user: userId,
      });

      if (!notification) return Result.fail('Notification not found', 404);

      if (!notification.isRead) {
        notification.isRead = true;
        notification.readAt = new Date();
        await notification.save();
      }

      return Result.ok(null);
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      return Result.fail(errorMessage, 500);
    }
  }

  async markAllAsRead(userId: string): Promise<Result<null>> {
    try {
      const userExists = await UserModel.exists({ _id: userId });
      if (!userExists) return Result.fail('User not found', 404);

      await NotificationModel.updateMany(
        {
          user: userId,
          isRead: false,
        },
        {
          $set: {
            isRead: true,
            readAt: new Date(),
          },
        }
      );

      return Result.ok(null);
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      return Result.fail(errorMessage, 500);
    }
  }

  async getSettings(
    userId: string
  ): Promise<Result<NotificationSettingsResponse>> {
    try {
      const settings = await this.getUserSettings(userId);
      if (!settings) return Result.fail('User not found', 404);

      return Result.ok({ settings });
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      return Result.fail(errorMessage, 500);
    }
  }

  async updateSettings(
    userId: string,
    updates: UpdateNotificationSettingsRequest
  ): Promise<Result<NotificationSettingsResponse>> {
    try {
      const currentSettings = await this.getUserSettings(userId);
      if (!currentSettings) return Result.fail('User not found', 404);

      const mergedSettings = NotificationMapper.mergeSettings(
        currentSettings,
        updates
      );

      await UserModel.updateOne(
        { _id: userId },
        { $set: { notificationSettings: mergedSettings } }
      );

      return Result.ok({ settings: mergedSettings });
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      return Result.fail(errorMessage, 500);
    }
  }

  // ── Device tokens (Stage 2.3) ──────────────────────────────────────────────
  async registerDeviceToken(userId: string, token: string): Promise<void> {
    await UserModel.updateOne(
      { _id: userId },
      { $addToSet: { fcmTokens: token } }
    );
  }

  async unregisterDeviceToken(userId: string, token: string): Promise<void> {
    await UserModel.updateOne(
      { _id: userId },
      { $pull: { fcmTokens: token } }
    );
  }

  /**
   * Create an in-app notification row AND (best-effort) send an FCM push to the
   * user's registered devices. Push is fail-safe — a failure logs and is ignored
   * so the caller (e.g. an order status change) never breaks. Dead tokens
   * returned by FCM are pruned.
   */
  async createNotification(input: {
    userId: string;
    sectionType?: NotificationSectionTypeValue;
    title: string;
    body: string;
    cta?: {
      label: string;
      targetType: NotificationCtaTargetTypeValue;
      targetId?: string;
    };
    data?: Record<string, string>;
  }): Promise<void> {
    try {
      await NotificationModel.create({
        user: new Types.ObjectId(input.userId),
        sectionType: input.sectionType ?? NotificationSectionType.SYSTEM_UPDATES,
        title: input.title,
        body: input.body,
        cta: input.cta ?? {
          label: '',
          targetType: NotificationCtaTargetType.NONE,
        },
        isRead: false,
      });
    } catch (error) {
      // In-app write failure shouldn't break the triggering flow.
      const msg = error instanceof Error ? error.message : 'Unknown error';
      logInfo(`[Notification] in-app create failed: ${msg}`);
    }

    // Best-effort push.
    try {
      const user = await UserModel.findById(input.userId)
        .select('fcmTokens')
        .lean<{ fcmTokens?: string[] } | null>();
      const tokens = user?.fcmTokens ?? [];
      if (tokens.length === 0) return;
      const dead = await fcmSender.sendToTokens(tokens, {
        title: input.title,
        body: input.body,
        data: input.data,
      });
      if (dead.length > 0) {
        await UserModel.updateOne(
          { _id: input.userId },
          { $pull: { fcmTokens: { $in: dead } } }
        );
      }
    } catch (error) {
      const msg = error instanceof Error ? error.message : 'Unknown error';
      logInfo(`[Notification] push failed: ${msg}`);
    }
  }

  /**
   * Admin broadcast: fan a single notification out to EVERY user that has at
   * least one registered device token, and write an in-app row per user so it
   * shows in their notifications list too. The optional cta carries a deep-link
   * target (brand/product/category) the mobile app routes to on tap.
   */
  async broadcastNotification(input: {
    title: string;
    body: string;
    cta?: {
      label: string;
      targetType: NotificationCtaTargetTypeValue;
      targetId?: string;
    };
    imageUrl?: string | null;
  }): Promise<{ recipients: number; tokens: number }> {
    const cta = input.cta ?? {
      label: '',
      targetType: NotificationCtaTargetType.NONE,
    };

    // Deep-link data delivered with the push payload (all strings for FCM).
    const data: Record<string, string> = {
      targetType: cta.targetType,
    };
    if (cta.targetId) data.targetId = cta.targetId;

    // Pull every user with tokens.
    const users = await UserModel.find({
      fcmTokens: { $exists: true, $ne: [] },
    })
      .select('_id fcmTokens')
      .lean<Array<{ _id: Types.ObjectId; fcmTokens?: string[] }>>();

    // In-app rows (best-effort, bulk).
    try {
      if (users.length > 0) {
        await NotificationModel.insertMany(
          users.map(u => ({
            user: u._id,
            sectionType: NotificationSectionType.SYSTEM_UPDATES,
            title: input.title,
            body: input.body,
            cta,
            imageUrl: input.imageUrl ?? null,
            isRead: false,
          }))
        );
      }
    } catch (error) {
      const msg = error instanceof Error ? error.message : 'Unknown error';
      logInfo(`[Notification] broadcast in-app write failed: ${msg}`);
    }

    // Fan out push in ≤500-token batches (FCM multicast limit).
    const allTokens = users.flatMap(u => u.fcmTokens ?? []);
    let sent = 0;
    for (let i = 0; i < allTokens.length; i += 500) {
      const batch = allTokens.slice(i, i + 500);
      try {
        const dead = await fcmSender.sendToTokens(batch, {
          title: input.title,
          body: input.body,
          data,
        });
        sent += batch.length - dead.length;
        if (dead.length > 0) {
          await UserModel.updateMany(
            { fcmTokens: { $in: dead } },
            { $pull: { fcmTokens: { $in: dead } } }
          );
        }
      } catch (error) {
        const msg = error instanceof Error ? error.message : 'Unknown error';
        logInfo(`[Notification] broadcast batch failed: ${msg}`);
      }
    }

    logInfo(
      `[Notification] broadcast → ${users.length} users, ${sent}/${allTokens.length} tokens`
    );
    return { recipients: users.length, tokens: allTokens.length };
  }
}

export const notificationService = new NotificationService();
