import { OrderStatusType } from './orders';

export const DashboardPeriod = {
  DAILY: 'daily',
  WEEKLY: 'weekly',
  MONTHLY: 'monthly',
} as const;

export type DashboardPeriodType =
  (typeof DashboardPeriod)[keyof typeof DashboardPeriod];

export const DASHBOARD_DEFAULT_TIMEZONE = 'Asia/Riyadh';

export const DashboardStatus = {
  PENDING: 'pending',
  PREPARING: 'preparing',
  OUT_FOR_DELIVERY: 'outForDelivery',
  DELIVERED: 'delivered',
  CANCELLED: 'cancelled',
} as const;

export type DashboardStatusType =
  (typeof DashboardStatus)[keyof typeof DashboardStatus];

export const DASHBOARD_STATUS_ORDER: DashboardStatusType[] = [
  DashboardStatus.PENDING,
  DashboardStatus.PREPARING,
  DashboardStatus.OUT_FOR_DELIVERY,
  DashboardStatus.DELIVERED,
  DashboardStatus.CANCELLED,
];

export const DashboardStatusByOrderStatus: Record<
  OrderStatusType,
  DashboardStatusType
> = {
  pending: DashboardStatus.PENDING,
  preparing: DashboardStatus.PREPARING,
  cancellation_requested: DashboardStatus.PENDING,
  out_for_delivery: DashboardStatus.OUT_FOR_DELIVERY,
  delivered: DashboardStatus.DELIVERED,
  cancelled: DashboardStatus.CANCELLED,
};
