import { DashboardPeriod } from '@/shared/constants/dashboard';
import { z } from 'zod';

export const vendorDashboardQuerySchema = z
  .object({
    period: z
      .enum(Object.values(DashboardPeriod) as [string, ...string[]])
      .optional()
      .default(DashboardPeriod.MONTHLY),
    // Optional `YYYY-MM` — scopes the stat cards to that month (default: current).
    month: z
      .string()
      .regex(/^\d{4}-(0[1-9]|1[0-2])$/, 'month must be YYYY-MM')
      .optional(),
  })
  .openapi('VendorDashboardQueryRequest');
