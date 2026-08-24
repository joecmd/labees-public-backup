import { z } from 'zod';

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid application ID');

const passwordSchema = z
  .string()
  .min(8)
  .max(100)
  .regex(/[a-z]/, 'Password must contain a lowercase letter')
  .regex(/[A-Z]/, 'Password must contain an uppercase letter')
  .regex(/[0-9]/, 'Password must contain a number')
  .regex(/[^A-Za-z0-9]/, 'Password must contain a special character');

export const submitVendorApplicationSchema = z
  .object({
    fullName: z.string().trim().min(2).max(100),
    email: z.string().trim().toLowerCase().email(),
    phoneNumber: z
      .string()
      .transform(value => value.replace(/[\s()-]/g, ''))
      .refine(value => /^\+974\d{8}$/.test(value), {
        message: 'Use a Qatar phone number in +974XXXXXXXX format',
      }),
    licenseNumber: z.string().trim().max(120).optional(),
    verificationMethod: z.enum(['email', 'phone']),
    firebaseIdToken: z.string().min(100),
    password: passwordSchema,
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

export const vendorApplicationParamsSchema = z.object({
  applicationId: objectIdSchema,
});

export const reviewVendorApplicationSchema = z.object({
  reason: z.string().trim().max(500).optional(),
});

export type SubmitVendorApplicationRequest = z.infer<
  typeof submitVendorApplicationSchema
>;
