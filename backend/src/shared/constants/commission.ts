/**
 * Vendor commission plans. Each vendor's brand is assigned a plan; the platform
 * takes `rate` of the product subtotal (shipping excluded) on every DELIVERED
 * order. Plans are a fixed set (not DB-managed) — mirror the OrderStatus enum.
 */
export const CommissionPlan = {
  TIER_0: 'tier_0',
  TIER_10: 'tier_10',
  TIER_15: 'tier_15',
  TIER_20: 'tier_20',
  TIER_25: 'tier_25',
} as const;

export type CommissionPlanType =
  (typeof CommissionPlan)[keyof typeof CommissionPlan];

/** Fractional commission rate per plan (0 = 0%, 0.10 = 10%). */
export const CommissionRateByPlan: Record<CommissionPlanType, number> = {
  tier_0: 0,
  tier_10: 0.1,
  tier_15: 0.15,
  tier_20: 0.2,
  tier_25: 0.25,
};

/** Default testing tier for newly created brands and vendor starter stores. */
export const DEFAULT_COMMISSION_PLAN: CommissionPlanType = CommissionPlan.TIER_0;
export const DEFAULT_COMMISSION_RATE =
  CommissionRateByPlan[DEFAULT_COMMISSION_PLAN];
