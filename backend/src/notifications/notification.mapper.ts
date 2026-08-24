import { Notification } from '@/entities/notification.entity';
import {
  NotificationBadge,
  NotificationSectionLabels,
  NotificationSettings,
} from '@/shared/constants/notifications';
import {
  NotificationItemResponse,
  NotificationSectionResponse,
} from './notification.models';

export class NotificationMapper {
  static toNotificationItem(
    notification: Notification
  ): NotificationItemResponse {
    return {
      id: notification.id,
      badge: notification.isRead
        ? NotificationBadge.READ
        : NotificationBadge.NEW,
      title: notification.title,
      body: notification.body,
      cta: {
        label: notification.cta.label,
        targetType: notification.cta.targetType,
        targetId: notification.cta.targetId,
      },
      imageUrl: notification.imageUrl ?? null,
      isRead: notification.isRead,
      createdAt: notification.createdAt,
    };
  }

  static toSection(
    sectionType: keyof typeof NotificationSectionLabels,
    unreadCount: number,
    notifications: Notification[]
  ): NotificationSectionResponse {
    return {
      type: sectionType,
      label: NotificationSectionLabels[sectionType],
      unreadCount,
      notifications: notifications.map(this.toNotificationItem),
    };
  }

  static mergeSettings(
    current: NotificationSettings,
    updates: Partial<NotificationSettings>
  ): NotificationSettings {
    return {
      ...current,
      ...updates,
    };
  }
}
