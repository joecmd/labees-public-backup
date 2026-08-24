import {
  NotificationCtaTargetValue,
  NotificationSectionValue,
  NotificationSettings,
} from '@/shared/constants/notifications';

export type NotificationCta = {
  label: string;
  targetType: NotificationCtaTargetValue;
  targetId?: string;
};

export type BroadcastNotificationRequest = {
  title: string;
  body: string;
  targetType?: 'brand' | 'product' | 'category' | 'none';
  targetId?: string;
  imageUrl?: string;
};

export type NotificationItemResponse = {
  id: string;
  badge: 'New' | 'Read';
  title: string;
  body: string;
  cta: NotificationCta;
  imageUrl: string | null;
  isRead: boolean;
  createdAt: Date;
};

export type NotificationSectionResponse = {
  type: NotificationSectionValue;
  label: string;
  unreadCount: number;
  notifications: NotificationItemResponse[];
};

export type NotificationsListResponse = {
  totalUnreadCount: number;
  sections: NotificationSectionResponse[];
};

export type UnreadCountResponse = {
  count: number;
};

export type NotificationSettingsResponse = {
  settings: NotificationSettings;
};

export type NotificationIdParams = {
  notificationId: string;
};

export type UpdateNotificationSettingsRequest = Partial<NotificationSettings>;
