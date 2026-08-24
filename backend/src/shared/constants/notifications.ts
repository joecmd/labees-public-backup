export const NotificationSections = {
  FOLLOWED_BRANDS: 'followed_brands',
  SYSTEM_UPDATES: 'system_updates',
} as const;

export type NotificationSectionValue =
  (typeof NotificationSections)[keyof typeof NotificationSections];

export const NotificationSectionLabels: Record<
  NotificationSectionValue,
  string
> = {
  [NotificationSections.FOLLOWED_BRANDS]: 'Followed Brands',
  [NotificationSections.SYSTEM_UPDATES]: 'System Updates',
};

export const NotificationCtaTargets = {
  BRAND: 'brand',
  PRODUCT: 'product',
  CATEGORY: 'category',
  ORDER: 'order',
  URL: 'url',
  NONE: 'none',
} as const;

export type NotificationCtaTargetValue =
  (typeof NotificationCtaTargets)[keyof typeof NotificationCtaTargets];

export const NotificationBadge = {
  NEW: 'New',
  READ: 'Read',
} as const;

export type NotificationSettings = {
  general: boolean;
  orderUpdates: boolean;
  newProductAlerts: boolean;
  deliveryUpdates: boolean;
};

export const DEFAULT_NOTIFICATION_SETTINGS: NotificationSettings = {
  general: true,
  orderUpdates: true,
  newProductAlerts: true,
  deliveryUpdates: false,
};
