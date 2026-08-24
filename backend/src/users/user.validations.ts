import { UserGender } from '@/shared/constants/user';
import { z } from 'zod';

const updateUserInfoSchema = z
  .object({
    fullName: z.string().min(2).max(100).optional(),
    phoneNumber: z
      .string()
      .regex(
        /^\+?[0-9]{10,15}$/,
        'Phone number must contain only digits and optional + prefix'
      )
      .optional(),
    gender: z.enum(Object.values(UserGender)).optional(),
    avatarUrl: z.string().url('avatarUrl must be a valid URL').optional(),
    // Vendor per-event notification toggles. All keys optional so the client can
    // send a partial update (only the flags that changed).
    notificationPreferences: z
      .object({
        newOrder: z.boolean(),
        orderCancelled: z.boolean(),
        customOrder: z.boolean(),
        refundRequest: z.boolean(),
        productListingStatus: z.boolean(),
        paymentScheduled: z.boolean(),
        paymentCompleted: z.boolean(),
        newReview: z.boolean(),
        weeklySummary: z.boolean(),
        monthlySummary: z.boolean(),
      })
      .partial()
      .optional(),
    dob: z
      .string()
      .regex(/^\d{4}-\d{2}-\d{2}$/, 'Date must be in YYYY-MM-DD format')
      .transform(dateStr => {
        const date = new Date(dateStr);
        if (isNaN(date.getTime())) {
          throw new Error('Invalid date');
        }
        return date;
      })
      .optional(),
  })
  .refine(
    data => {
      // At least one field must be provided for update
      return Object.keys(data).length > 0;
    },
    {
      message: 'At least one field must be provided for update',
    }
  )
  .superRefine((data, ctx) => {
    // Check if user is at least 18 years old (only if dob is being updated)
    if (data.dob) {
      const today = new Date();
      const eighteenYearsAgo = new Date(
        today.getFullYear() - 18,
        today.getMonth(),
        today.getDate()
      );

      if (data.dob > eighteenYearsAgo) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          message: 'You must be at least 18 years old',
          path: ['dob'],
        });
      }
    }
  })
  .openapi('UpdateUserInfoRequest');

export { updateUserInfoSchema };
