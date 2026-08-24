import { localizedContentSchema } from '@/categories/category.validations';
import { CommissionPlan } from '@/shared/constants/commission';
import { UserGender } from '@/shared/constants/user';
import { z } from 'zod';

// MongoDB ObjectId validation
const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

// Brand validation schemas
const createBrandSchema = z
  .object({
    name: localizedContentSchema,
    description: localizedContentSchema.optional(),
    logoUrl: z.string().url('Invalid logo URL format').optional(),
    coverUrl: z.string().url('Invalid cover URL format').optional(),
    categoryIds: z.array(objectIdSchema).optional(),
    contact: z
      .object({
        phone: z.string().trim().max(30).optional(),
        email: z.string().trim().email('Invalid contact email').optional(),
        whatsapp: z.string().trim().max(30).optional(),
      })
      .optional(),
    location: z
      .object({
        address: z.string().trim().max(500).optional(),
        city: z.string().trim().max(100).optional(),
        country: z.string().trim().max(100).optional(),
        coordinates: z
          .object({
            lat: z.number().min(-90).max(90),
            lng: z.number().min(-180).max(180),
          })
          .optional(),
      })
      .optional(),
    socialLinks: z
      .array(
        z.object({
          platform: z.string().trim().min(1).max(50),
          url: z.string().trim().url('Invalid social link URL'),
        })
      )
      .optional(),
    onboardingComplete: z.boolean().optional(),
    // Required: the vendor's commission tier, resolved to a rate by the service.
    commissionPlan: z.enum(
      Object.values(CommissionPlan) as [string, ...string[]]
    ),
  })
  .openapi('CreateBrandRequest');

const updateBrandSchema = createBrandSchema
  .partial()
  .openapi('UpdateBrandRequest');

const updateBrandPayoutDetailsSchema = z
  .object({
    bankName: z.string().trim().min(2).max(120),
    accountName: z.string().trim().min(2).max(120),
    iban: z.string().trim().max(34).optional(),
    fawranNumber: z.string().trim().max(30).optional(),
  })
  .refine(data => Boolean(data.iban || data.fawranNumber), {
    message: 'IBAN or Fawran number is required',
  })
  .openapi('UpdateBrandPayoutDetailsRequest');

// Brand member validation schemas
const createBrandMemberSchema = z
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
        message: 'Brand member must be at least 18 years old',
        path: ['dob'],
      });
    }
  })
  .openapi('CreateBrandMemberRequest');

const updateBrandMemberSchema = createBrandMemberSchema
  .omit({ password: true, confirmPassword: true })
  .partial()
  .openapi('UpdateBrandMemberRequest');

// Params validation
const brandParamsSchema = z
  .object({
    brandId: objectIdSchema,
  })
  .openapi('BrandParamsRequest');

const brandMemberParamsSchema = z
  .object({
    brandId: objectIdSchema,
    memberId: objectIdSchema,
  })
  .openapi('BrandMemberParamsRequest');

// Query params validation
const brandListQuerySchema = z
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
    categoryId: objectIdSchema.optional(),
    categoryIds: z
      .string()
      .transform(val =>
        val
          .split(',')
          .map(id => id.trim())
          .filter(id => id.length > 0)
      )
      .pipe(z.array(objectIdSchema))
      .optional(),
    search: z
      .string()
      .max(100, 'Search query must not exceed 100 characters')
      .optional(),
  })
  .openapi('BrandListQueryRequest');

// Query params for brand categories endpoint
const brandCategoriesQuerySchema = z
  .object({
    localized: z
      .string()
      .regex(/^(true|false)$/, 'Localized must be true or false')
      .optional(),
  })
  .openapi('BrandCategoriesQueryRequest');

// Query params for brand products endpoint
const brandProductsQuerySchema = z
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
    categoryId: objectIdSchema.optional(),
    categorySlug: z
      .string()
      .regex(/^[a-z0-9]+(?:-[a-z0-9]+)*$/, 'Invalid category slug format')
      .optional(),
    localized: z
      .string()
      .regex(/^(true|false)$/, 'Localized must be true or false')
      .optional(),
    search: z
      .string()
      .max(100, 'Search query must not exceed 100 characters')
      .optional(),
  })
  .refine(
    data => !data.categoryId || !data.categorySlug,
    'Cannot specify both categoryId and categorySlug'
  )
  .openapi('BrandProductsQueryRequest');

// Query params for brand reviews endpoint
const brandReviewsQuerySchema = z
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
    productId: objectIdSchema.optional(),
    rating: z
      .string()
      .regex(/^[1-5]$/, 'Rating must be between 1 and 5')
      .transform(val => parseInt(val, 10))
      .optional(),
    search: z
      .string()
      .max(100, 'Search query must not exceed 100 characters')
      .optional(),
  })
  .openapi('BrandReviewsQueryRequest');

// Brand section validation schemas
const createSectionSchema = z
  .object({
    title: z.string().trim().min(1).max(200),
    description: z.string().trim().max(1000).optional(),
    productIds: z.array(objectIdSchema).optional().default([]),
    displayOrder: z.number().int().min(0).optional().default(0),
    isActive: z.boolean().optional().default(true),
  })
  .openapi('CreateBrandSectionRequest');

const updateSectionSchema = createSectionSchema
  .partial()
  .refine(data => Object.keys(data).length > 0, {
    message: 'At least one field is required',
  })
  .openapi('UpdateBrandSectionRequest');

const sectionParamsSchema = z
  .object({
    brandId: objectIdSchema,
    sectionId: objectIdSchema,
  })
  .openapi('BrandSectionParamsRequest');

// Query params for brand issues endpoint
const brandIssuesQuerySchema = z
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
    search: z.string().trim().max(100).optional(),
  })
  .openapi('BrandIssuesQueryRequest');

export {
  brandCategoriesQuerySchema,
  brandIssuesQuerySchema,
  brandListQuerySchema,
  brandMemberParamsSchema,
  brandParamsSchema,
  brandProductsQuerySchema,
  brandReviewsQuerySchema,
  createBrandMemberSchema,
  createBrandSchema,
  createSectionSchema,
  sectionParamsSchema,
  updateBrandMemberSchema,
  updateBrandSchema,
  updateBrandPayoutDetailsSchema,
  updateSectionSchema,
};
