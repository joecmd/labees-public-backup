export const OrderStatus = {
  PENDING: 'pending',
  PREPARING: 'preparing',
  CANCELLATION_REQUESTED: 'cancellation_requested',
  OUT_FOR_DELIVERY: 'out_for_delivery',
  DELIVERED: 'delivered',
  CANCELLED: 'cancelled',
} as const;

export type OrderStatusType = (typeof OrderStatus)[keyof typeof OrderStatus];

// Notification copy per status — short label + friendly subtitle. IDENTICAL
// wording is shown to customer & vendor (Stage 2.3). Used for the customer's
// order-status push/in-app notifications.
export const OrderStatusNotificationCopy: Record<
  OrderStatusType,
  { label: string; subtitle: string }
> = {
  [OrderStatus.PENDING]: {
    label: 'Order placed',
    subtitle: 'Waiting for the vendor to accept your order.',
  },
  [OrderStatus.PREPARING]: {
    label: 'Order accepted',
    subtitle: 'The vendor is preparing your order.',
  },
  [OrderStatus.CANCELLATION_REQUESTED]: {
    label: 'Cancellation requested',
    subtitle: 'Your cancellation request is being reviewed.',
  },
  [OrderStatus.OUT_FOR_DELIVERY]: {
    label: 'Out for delivery',
    subtitle: 'Your order is on its way.',
  },
  [OrderStatus.DELIVERED]: {
    label: 'Delivered',
    subtitle: 'Your order has been delivered. Enjoy!',
  },
  [OrderStatus.CANCELLED]: {
    label: 'Order cancelled',
    subtitle: 'Your order has been cancelled.',
  },
};

// Valid status transitions
export const OrderStatusTransitions: Record<
  OrderStatusType,
  OrderStatusType[]
> = {
  [OrderStatus.PENDING]: [
    OrderStatus.PREPARING,
    OrderStatus.CANCELLATION_REQUESTED,
    OrderStatus.CANCELLED,
  ],
  [OrderStatus.PREPARING]: [
    OrderStatus.CANCELLATION_REQUESTED,
    OrderStatus.OUT_FOR_DELIVERY,
    OrderStatus.CANCELLED,
  ],
  [OrderStatus.CANCELLATION_REQUESTED]: [OrderStatus.CANCELLED],
  [OrderStatus.OUT_FOR_DELIVERY]: [
    OrderStatus.DELIVERED,
    OrderStatus.CANCELLED,
  ],
  [OrderStatus.DELIVERED]: [],
  [OrderStatus.CANCELLED]: [],
};

export function isValidStatusTransition(
  currentStatus: OrderStatusType,
  newStatus: OrderStatusType
): boolean {
  return OrderStatusTransitions[currentStatus]?.includes(newStatus) ?? false;
}

/**
 * Transitions a VENDOR (brand owner) may perform directly.
 *
 * Flow (see READ-FIRST/00-PROJECT-VISION.md §3):
 *  - PENDING   -> PREPARING        (vendor ACCEPTS the order)
 *  - PENDING   -> CANCELLED        (vendor DECLINES the order; requires a reason)
 *  - PREPARING -> OUT_FOR_DELIVERY ("Finished Preparing" — hands off to ShipBee)
 *
 * The vendor CANNOT set DELIVERED: that is performed by the system (ShipBee
 * polling / mock driver) — see SystemOrderStatusTransitions. This is why marking
 * "Delivered" from the vendor UI previously failed with INVALID_STATUS_TRANSITION.
 */
export const VendorOrderStatusTransitions: Record<
  OrderStatusType,
  OrderStatusType[]
> = {
  [OrderStatus.PENDING]: [OrderStatus.PREPARING, OrderStatus.CANCELLED],
  [OrderStatus.PREPARING]: [OrderStatus.OUT_FOR_DELIVERY],
  [OrderStatus.CANCELLATION_REQUESTED]: [OrderStatus.CANCELLED],
  [OrderStatus.OUT_FOR_DELIVERY]: [],
  [OrderStatus.DELIVERED]: [],
  [OrderStatus.CANCELLED]: [],
};

export function isValidVendorStatusTransition(
  currentStatus: OrderStatusType,
  newStatus: OrderStatusType
): boolean {
  return (
    VendorOrderStatusTransitions[currentStatus]?.includes(newStatus) ?? false
  );
}

/**
 * Transitions the SYSTEM performs automatically (ShipBee poller / mock driver),
 * never triggered directly by a vendor. Keeps DELIVERED out of vendor control
 * while still allowing the delivery lifecycle to complete.
 */
export const SystemOrderStatusTransitions: Record<
  OrderStatusType,
  OrderStatusType[]
> = {
  [OrderStatus.PENDING]: [OrderStatus.CANCELLED],
  [OrderStatus.PREPARING]: [OrderStatus.OUT_FOR_DELIVERY, OrderStatus.CANCELLED],
  [OrderStatus.CANCELLATION_REQUESTED]: [OrderStatus.CANCELLED],
  [OrderStatus.OUT_FOR_DELIVERY]: [OrderStatus.DELIVERED, OrderStatus.CANCELLED],
  [OrderStatus.DELIVERED]: [],
  [OrderStatus.CANCELLED]: [],
};

export function isValidSystemStatusTransition(
  currentStatus: OrderStatusType,
  newStatus: OrderStatusType
): boolean {
  return (
    SystemOrderStatusTransitions[currentStatus]?.includes(newStatus) ?? false
  );
}
