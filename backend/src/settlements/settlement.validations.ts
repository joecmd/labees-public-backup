import { CommissionPlan } from '@/shared/constants/commission';
import { z } from 'zod';

export const settlementListQuerySchema = z.object({
  month: z.string().regex(/^\d{4}-(0[1-9]|1[0-2])$/),
});

export const settlementBrandParamsSchema = z.object({
  brandId: z.string().regex(/^[a-fA-F0-9]{24}$/),
});

export const bankDetailsSchema = z
  .object({
    bankName: z.string().trim().min(2).max(120),
    accountName: z.string().trim().min(2).max(120),
    iban: z.string().trim().max(34).optional(),
    fawranNumber: z.string().trim().max(30).optional(),
    verified: z.boolean(),
  })
  .refine(data => Boolean(data.iban || data.fawranNumber), {
    message: 'IBAN or Fawran number is required',
  });

export const commissionSchema = z.object({
  plan: z.enum(Object.values(CommissionPlan) as [string, ...string[]]),
});

export const markPaidSchema = z.object({
  month: z.string().regex(/^\d{4}-(0[1-9]|1[0-2])$/),
  transferReference: z.string().trim().min(2).max(120),
  paidAt: z.string().datetime().optional(),
});
