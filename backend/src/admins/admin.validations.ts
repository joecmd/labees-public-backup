import { DashboardPeriod } from '@/shared/constants/dashboard';
import { OrderStatus } from '@/shared/constants/orders';
import { UserGender, UserRoles } from '@/shared/constants/user';
import { z } from 'zod';

// MongoDB ObjectId validation
const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

// Create brand owner schema
const createBrandOwnerSchema = z
  .object({
    fullName: z.string().min(2).max(100),
    email: z.string().email(),
    password: z.string().min(6).max(100),
    confirmPassword: z.string().min(6).max(100),
    phoneNumber: z
      .string()
      .regex(
        /^\+?[0-9]{10,15}$/,
        'Phone number must contain only digits and optional + prefix'
      ),
    gender: z.enum(Object.values(UserGender)),
    dob: z
      .string()
      .regex(/^\d{4}-\d{2}-\d{2}$/, 'Date must be in YYYY-MM-DD format')
      .transform(dateStr => {
        const date = new Date(dateStr);
        if (isNaN(date.getTime())) {
          throw new Error('Invalid date');
        }
        return date;
      }),
  })
  .superRefine((data, ctx) => {
    if (data.confirmPassword !== data.password) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'Passwords must match',
        path: ['confirmPassword'],
      });
    }

    // Check if user is at least 18 years old
    const today = new Date();
    const eighteenYearsAgo = new Date(
      today.getFullYear() - 18,
      today.getMonth(),
      today.getDate()
    );

    if (data.dob > eighteenYearsAgo) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'Brand owner must be at least 18 years old',
        path: ['dob'],
      });
    }
  })
  .openapi('CreateBrandOwnerRequest');

// Update brand owner schema (all fields optional except confirmPassword)
const updateBrandOwnerSchema = createBrandOwnerSchema
  .omit({ password: true, confirmPassword: true })
  .partial()
  .openapi('UpdateBrandOwnerRequest');

// Brand owner params validation
const brandOwnerParamsSchema = z
  .object({
    brandOwnerId: objectIdSchema,
  })
  .openapi('BrandOwnerParamsRequest');

// Query params for brand owner listing
const brandOwnerListQuerySchema = z
  .object({
    page: z
      .string()
      .regex(/^\d+$/, 'Page must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0, 'Page must be greater than 0')
      .optional()
      .default(1),
    limit: z
      .string()
      .regex(/^\d+$/, 'Limit must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0 && val <= 100, 'Limit must be between 1 and 100')
      .optional()
      .default(10),
  })
  .openapi('BrandOwnerListQueryRequest');

const adminDashboardQuerySchema = z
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
  .openapi('AdminDashboardQueryRequest');

const adminOrderParamsSchema = z
  .object({
    orderId: objectIdSchema,
  })
  .openapi('AdminOrderParamsRequest');

const normalizedOrderStatusSchema = z
  .enum(
    [
      OrderStatus.PENDING,
      OrderStatus.PREPARING,
      OrderStatus.CANCELLATION_REQUESTED,
      OrderStatus.OUT_FOR_DELIVERY,
      OrderStatus.DELIVERED,
      OrderStatus.CANCELLED,
      'outForDelivery',
    ] as const,
    {
      message: 'Invalid order status',
    }
  )
  .transform(status =>
    status === 'outForDelivery' ? OrderStatus.OUT_FOR_DELIVERY : status
  );

const adminOrderListQuerySchema = z
  .object({
    page: z
      .string()
      .regex(/^\d+$/, 'Page must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0, 'Page must be greater than 0')
      .optional()
      .default(1),
    limit: z
      .string()
      .regex(/^\d+$/, 'Limit must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0 && val <= 100, 'Limit must be between 1 and 100')
      .optional()
      .default(10),
    status: normalizedOrderStatusSchema.optional(),
    search: z
      .string()
      .trim()
      .min(1)
      .max(100, 'Search query must not exceed 100 characters')
      .optional(),
    sort: z
      .string()
      .trim()
      .regex(/^(createdAt|total)_(asc|desc)$/)
      .optional(),
  })
  .openapi('AdminOrderListQueryRequest');

const adminUpdateOrderStatusSchema = z
  .object({
    status: z
      .enum(
        [
          OrderStatus.PENDING,
          OrderStatus.PREPARING,
          OrderStatus.OUT_FOR_DELIVERY,
          OrderStatus.DELIVERED,
          OrderStatus.CANCELLED,
          'outForDelivery',
        ] as const,
        {
          message: 'Invalid order status',
        }
      )
      .transform(status =>
        status === 'outForDelivery' ? OrderStatus.OUT_FOR_DELIVERY : status
      ),
  })
  .openapi('AdminUpdateOrderStatusRequest');

const adminAddOrderNoteSchema = z
  .object({
    text: z.string().trim().min(1).max(1000),
  })
  .openapi('AdminAddOrderNoteRequest');

const adminSettingsUpdateSchema = z
  .object({
    shippingFee: z.number().positive().optional(),
    supportPhone: z.string().trim().max(30).optional(),
    supportEmail: z
      .union([z.literal(''), z.string().trim().email()])
      .optional(),
  })
  .refine(data => Object.keys(data).length > 0, {
    message: 'At least one setting field is required',
  })
  .openapi('AdminSettingsUpdateRequest');

const adminUserListQuerySchema = z
  .object({
    page: z
      .string()
      .regex(/^\d+$/, 'Page must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0, 'Page must be greater than 0')
      .optional()
      .default(1),
    limit: z
      .string()
      .regex(/^\d+$/, 'Limit must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0 && val <= 100, 'Limit must be between 1 and 100')
      .optional()
      .default(10),
    role: z
      .enum([UserRoles.CUSTOMER, UserRoles.BRAND_OWNER, UserRoles.ADMIN])
      .optional(),
    search: z.string().trim().min(1).max(100).optional(),
    sort: z
      .string()
      .trim()
      .regex(/^(createdAt|fullName|email)_(asc|desc)$/)
      .optional(),
  })
  .openapi('AdminUserListQueryRequest');

const createAdminUserSchema = createBrandOwnerSchema
  .extend({
    role: z.enum([UserRoles.ADMIN, UserRoles.CUSTOMER]),
  })
  .openapi('CreateAdminUserRequest');

const adminUserParamsSchema = z
  .object({
    customerId: objectIdSchema,
  })
  .openapi('AdminUserParamsRequest');

const adminOrdersStatsQuerySchema = z
  .object({
    period: z
      .enum(Object.values(DashboardPeriod) as [string, ...string[]])
      .optional()
      .default(DashboardPeriod.MONTHLY),
  })
  .openapi('AdminOrdersStatsQueryRequest');

const adminOrderIssuesQuerySchema = z
  .object({
    page: z
      .string()
      .regex(/^\d+$/, 'Page must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0, 'Page must be greater than 0')
      .optional()
      .default(1),
    limit: z
      .string()
      .regex(/^\d+$/, 'Limit must be a number')
      .transform(val => parseInt(val, 10))
      .refine(val => val > 0 && val <= 100, 'Limit must be between 1 and 100')
      .optional()
      .default(10),
    status: z
      .enum(['submitted', 'under_review', 'resolved', 'rejected'])
      .optional(),
    type: z
      .enum(['missing_item', 'wrong_item', 'damaged_item', 'late_order'])
      .optional(),
    search: z
      .string()
      .trim()
      .min(1)
      .max(100, 'Search query must not exceed 100 characters')
      .optional(),
  })
  .openapi('AdminOrderIssuesQueryRequest');

const adminCustomerUpdateSchema = z
  .object({
    fullName: z.string().min(2).max(100).optional(),
    email: z.string().email().optional(),
    phoneNumber: z
      .string()
      .regex(
        /^\+?[0-9]{10,15}$/,
        'Phone number must contain only digits and optional + prefix'
      )
      .optional(),
    gender: z.enum(Object.values(UserGender)).optional(),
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
  .refine(data => Object.keys(data).length > 0, {
    message: 'At least one field is required',
  })
  .openapi('AdminCustomerUpdateRequest');

// Route param for the generic admin user endpoints (PUT/GET /admin/users/:userId).
const adminUserIdParamsSchema = z
  .object({
    userId: objectIdSchema,
  })
  .openapi('AdminUserIdParamsRequest');

// Update a user from the admin users list — role-agnostic (admin or customer),
// unlike adminCustomerUpdateSchema which is customer-only. No phone/gender/dob
// (admins don't have them). `password` is an optional reset. `role` may only be
// admin or customer (super_admin is out of scope and rejected in the service).
const adminUserUpdateSchema = z
  .object({
    fullName: z.string().min(2).max(100).optional(),
    email: z.string().email().optional(),
    password: z.string().min(6).max(100).optional(),
    role: z.enum([UserRoles.ADMIN, UserRoles.CUSTOMER]).optional(),
  })
  .refine(data => Object.keys(data).length > 0, {
    message: 'At least one field is required',
  })
  .openapi('AdminUserUpdateRequest');

const adminUserSuspensionSchema = z
  .object({
    suspended: z.boolean(),
    reason: z.string().trim().min(2).max(500).optional(),
  })
  .superRefine((data, ctx) => {
    if (data.suspended && !data.reason) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        path: ['reason'],
        message: 'Suspension reason is required',
      });
    }
  })
  .openapi('AdminUserSuspensionRequest');

const adminSettingsPaymentMethodsSchema = z
  .object({
    methods: z
      .array(
        z.object({
          type: z.string().trim().min(1),
          enabled: z.boolean(),
        })
      )
      .min(1),
  })
  .openapi('AdminSettingsPaymentMethodsRequest');

const adminSettingsNotificationsSchema = z
  .object({
    channels: z
      .object({
        email: z.boolean().optional(),
        push: z.boolean().optional(),
        sms: z.boolean().optional(),
      })
      .optional(),
    templates: z
      .object({
        orderConfirmation: z.boolean().optional(),
        statusUpdate: z.boolean().optional(),
      })
      .optional(),
  })
  .openapi('AdminSettingsNotificationsRequest');

export {
  adminCustomerUpdateSchema,
  adminUserIdParamsSchema,
  adminUserUpdateSchema,
  adminUserSuspensionSchema,
  adminDashboardQuerySchema,
  adminOrderIssuesQuerySchema,
  adminOrderListQuerySchema,
  adminOrderParamsSchema,
  adminOrdersStatsQuerySchema,
  adminSettingsNotificationsSchema,
  adminSettingsPaymentMethodsSchema,
  adminSettingsUpdateSchema,
  adminUpdateOrderStatusSchema,
  adminAddOrderNoteSchema,
  adminUserListQuerySchema,
  adminUserParamsSchema,
  brandOwnerListQuerySchema,
  brandOwnerParamsSchema,
  createAdminUserSchema,
  createBrandOwnerSchema,
  updateBrandOwnerSchema,
};
