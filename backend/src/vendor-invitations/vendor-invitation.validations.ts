import { z } from 'zod';

const qatarPhoneSchema = z
  .string()
  .transform(value => value.replace(/[\s()-]/g, ''))
  .refine(value => /^\+974\d{8}$/.test(value), {
    message: 'Use a Qatar phone number in +974XXXXXXXX format',
  });

export const createVendorInvitationSchema = z.object({
  fullName: z.string().trim().min(2).max(100),
  email: z.string().trim().toLowerCase().email(),
  phoneNumber: qatarPhoneSchema,
});

export const vendorInvitationTokenParamsSchema = z.object({
  token: z.string().min(32).max(200),
});

export const vendorInvitationIdParamsSchema = z.object({
  invitationId: z.string().regex(/^[0-9a-fA-F]{24}$/, 'Invalid invitation ID'),
});

export const claimVendorInvitationSchema = z
  .object({
    firebaseIdToken: z.string().min(100),
    email: z.string().trim().toLowerCase().email(),
    password: z
      .string()
      .min(8)
      .max(100)
      .regex(/[a-z]/, 'Password must contain a lowercase letter')
      .regex(/[A-Z]/, 'Password must contain an uppercase letter')
      .regex(/[0-9]/, 'Password must contain a number')
      .regex(/[^A-Za-z0-9]/, 'Password must contain a special character'),
    confirmPassword: z.string().min(8).max(100),
  })
  .superRefine((data, ctx) => {
    if (data.password !== data.confirmPassword) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'Passwords must match',
        path: ['confirmPassword'],
      });
    }
  });

export type CreateVendorInvitationRequest = z.infer<
  typeof createVendorInvitationSchema
>;
export type ClaimVendorInvitationRequest = z.infer<
  typeof claimVendorInvitationSchema
>;
