import {
  ProductDeliveryTimes,
  ProductDiscountTypes,
} from '@/shared/constants/product';
import { extendZodWithOpenApi } from '@asteasolutions/zod-to-openapi';
import { z } from 'zod';
import { localizedContentSchema } from '@/categories/category.validations';

extendZodWithOpenApi(z);

// MongoDB ObjectId validation
const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

// Product DESCRIPTION localized schema. The shared `localizedContentSchema`
// caps `name` at 200 chars (correct for real names), but the product mapper
// reads a product's description out of the `.name` subfield, so a long
// AI-generated description overflowed that 200 cap → 422. This mirror allows up
// to 2000 chars in `.name` for the description field only (product `name` keeps
// the strict shared schema). `ar` is optional so Arabic description can be
// blank.
const productDescriptionLocaleSchema = z.object({
  name: z
    .string()
    .max(2000, 'Description must not exceed 2000 characters')
    .trim(),
  description: z
    .string()
    .max(2000, 'Description must not exceed 2000 characters')
    .trim()
    .optional(),
});
const productDescriptionSchema = z.object({
  en: productDescriptionLocaleSchema,
  ar: productDescriptionLocaleSchema.partial().optional(),
});

// Product variant validation schema
const productVariantSchema = z
  .object({
    size: z
      .string({ message: 'Size or volume must be a string' })
      .trim()
      .min(1, 'Size or volume cannot be empty')
      .max(30, 'Size or volume must not exceed 30 characters')
      .optional(),
    color: z
      .string({ message: 'Color must be a string' })
      .min(1, 'Color cannot be empty')
      .trim()
      .optional(),
    colorHex: z
      .string({
        message: 'Color hex must be a string',
      })
      .regex(/^#([A-Fa-f0-9]{6}|[A-Fa-f0-9]{3})$/, 'Invalid hex color format')
      .trim()
      .optional(),
    price: z
      .number({
        message: 'Variant price is required and must be a number',
      })
      .min(0, 'Variant price cannot be negative'),
    stock: z
      .number({
        message: 'Stock must be a number',
      })
      .int('Stock must be an integer')
      .min(0, 'Stock cannot be negative')
      .default(0),
    imagePaths: z
      .array(z.string().url('Invalid image URL'))
      .min(1, 'At least one image is required for variant')
      .max(10, 'Maximum 10 images allowed per variant'),
  })
  .refine(
    variant => Boolean(variant.size || variant.color || variant.colorHex),
    {
      message: 'A variant must include a size/volume or a color',
      path: ['size'],
    }
  )
  .openapi('ProductVariantRequest');

// Product creation schema
const createProductSchema = z
  .object({
    name: localizedContentSchema,
    description: productDescriptionSchema.optional(),
    originalPrice: z
      .number()
      .positive('Original price must be a positive number')
      .min(0.01, 'Original price must be at least 0.01'),
    discount: z.number().min(0, 'Discount cannot be negative').optional(),
    discountType: z.enum(Object.values(ProductDiscountTypes)).optional(),
    // Products without variants can track a base quantity. Omitting the flag
    // preserves the legacy unlimited behavior; the vendor form sends it
    // explicitly for new inventory-managed products.
    stock: z
      .number()
      .int('Stock must be an integer')
      .min(0, 'Stock cannot be negative')
      .optional(),
    inventoryTracked: z.boolean().optional(),
    lowStockThreshold: z
      .number()
      .int('Low-stock threshold must be an integer')
      .min(0, 'Low-stock threshold cannot be negative')
      .optional(),
    deliveryTime: z.enum(Object.values(ProductDeliveryTimes)).optional(),
    deliveryNotes: z
      .string()
      .max(500, 'Delivery notes must not exceed 500 characters')
      .trim()
      .optional(),
    minOrderQty: z
      .number()
      .int('Minimum order quantity must be an integer')
      .min(0, 'Minimum order quantity cannot be negative')
      .optional()
      .default(1),
    maxOrderQty: z
      .number()
      .int('Maximum order quantity must be an integer')
      .min(0, 'Maximum order quantity cannot be negative')
      .optional()
      .default(0),
    madeToOrder: z.boolean().optional().default(false),
    measurementFields: z
      .array(z.string().trim().min(1).max(60))
      .max(20, 'Maximum 20 measurement fields allowed')
      .optional()
      .default([]),
    sizeGuideUrl: z.string().url('Invalid size guide URL').optional(),
    labels: z
      .array(objectIdSchema)
      .max(30, 'Maximum 30 labels allowed')
      .optional()
      .default([]),
    brandId: objectIdSchema,
    categoryId: objectIdSchema,
    images: z
      .array(z.string().url('Invalid image URL'))
      .min(1, 'At least one image is required')
      .max(10, 'Maximum 10 images allowed'),
    variants: z
      .array(productVariantSchema)
      .max(50, 'Maximum 50 variants allowed')
      .optional(),
  })
  .openapi('CreateProductRequest');

// Product update schema (all fields optional).
// The defaulted create fields are re-declared WITHOUT defaults: `.partial()`
// keeps `.default()`, which would inject e.g. `madeToOrder: false` and
// `labels: []` into every partial update body and silently wipe stored values.
const updateProductSchema = createProductSchema
  .partial()
  .extend({
    minOrderQty: z
      .number()
      .int('Minimum order quantity must be an integer')
      .min(0, 'Minimum order quantity cannot be negative')
      .optional(),
    maxOrderQty: z
      .number()
      .int('Maximum order quantity must be an integer')
      .min(0, 'Maximum order quantity cannot be negative')
      .optional(),
    madeToOrder: z.boolean().optional(),
    measurementFields: z
      .array(z.string().trim().min(1).max(60))
      .max(20, 'Maximum 20 measurement fields allowed')
      .optional(),
    sizeGuideUrl: z
      .union([z.string().url('Invalid size guide URL'), z.literal('')])
      .optional(),
    labels: z
      .array(objectIdSchema)
      .max(30, 'Maximum 30 labels allowed')
      .optional(),
  })
  .openapi('UpdateProductRequest');

// Product params validation
const productParamsSchema = z
  .object({
    productId: objectIdSchema,
  })
  .openapi('ProductParamsRequest');

// Product image params validation
const productImageParamsSchema = z
  .object({
    productId: objectIdSchema,
    imageUrl: z.string().url('Invalid image URL format'),
  })
  .openapi('ProductImageParamsRequest');

// Update product images schema
const updateProductImagesSchema = z
  .object({
    imageUrls: z
      .array(z.string().url('Invalid image URL'))
      .min(1, 'At least one image URL is required')
      .max(10, 'Maximum 10 images allowed'),
  })
  .openapi('UpdateProductImagesRequest');

// Query params for product listing
const productListQuerySchema = z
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
    brandId: objectIdSchema.optional(),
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
    inStock: z
      .string()
      .regex(/^(true|false)$/, 'inStock must be true or false')
      .transform(val => val === 'true')
      .optional(),
  })
  .openapi('ProductListQueryRequest');

// Custom validation for discount logic
const createProductWithDiscountValidation = createProductSchema.superRefine(
  (data, ctx) => {
    if (data.discount !== undefined) {
      if (!data.discountType) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          message: 'Discount type is required when discount is provided',
          path: ['discountType'],
        });
      }

      if (data.discountType === ProductDiscountTypes.PERCENTAGE) {
        if (data.discount > 100) {
          ctx.addIssue({
            code: z.ZodIssueCode.custom,
            message: 'Percentage discount cannot exceed 100%',
            path: ['discount'],
          });
        }
      }

      if (data.discountType === ProductDiscountTypes.FIXED) {
        if (data.discount >= data.originalPrice) {
          ctx.addIssue({
            code: z.ZodIssueCode.custom,
            message:
              'Fixed discount cannot be greater than or equal to original price',
            path: ['discount'],
          });
        }
      }
    } else if (data.discountType) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'Discount amount is required when discount type is provided',
        path: ['discount'],
      });
    }

    // A "custom" delivery time needs the free-text note to explain it.
    if (
      data.deliveryTime === ProductDeliveryTimes.CUSTOM &&
      (!data.deliveryNotes || data.deliveryNotes.trim().length === 0)
    ) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'Delivery notes are required for a custom delivery time',
        path: ['deliveryNotes'],
      });
    }

    // maxOrderQty of 0 means "no limit"; otherwise it must be >= minOrderQty.
    if (
      data.maxOrderQty !== undefined &&
      data.maxOrderQty > 0 &&
      data.minOrderQty !== undefined &&
      data.maxOrderQty < data.minOrderQty
    ) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message:
          'Maximum order quantity must be greater than or equal to the minimum',
        path: ['maxOrderQty'],
      });
    }

    // A made-to-order product must define at least one measurement field so
    // the shopper knows what to provide.
    if (
      data.madeToOrder === true &&
      (!data.measurementFields || data.measurementFields.length === 0)
    ) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message:
          'At least one measurement field is required for a made-to-order product',
        path: ['measurementFields'],
      });
    }
  }
);

// Variant-specific validation schemas
const createProductVariantSchema = z
  .object({
    productId: objectIdSchema,
    variant: productVariantSchema,
  })
  .openapi('CreateProductVariantRequest');

const updateProductVariantSchema = z
  .object({
    productId: objectIdSchema,
    variantIndex: z.number().int().min(0, 'Variant index must be non-negative'),
    variant: productVariantSchema.partial(),
  })
  .openapi('UpdateProductVariantRequest');

const deleteProductVariantSchema = z
  .object({
    productId: objectIdSchema,
    variantIndex: z.number().int().min(0, 'Variant index must be non-negative'),
  })
  .openapi('DeleteProductVariantRequest');

// Category-based product filtering validation schemas
const productsByCategoryIdParamsSchema = z
  .object({
    categoryId: objectIdSchema,
  })
  .openapi('ProductsByCategoryIdParamsRequest');

const productsByCategorySlugParamsSchema = z
  .object({
    categorySlug: z
      .string()
      .min(1, 'Category slug cannot be empty')
      .regex(/^[a-z0-9]+(?:-[a-z0-9]+)*$/, 'Invalid category slug format'),
  })
  .openapi('ProductsByCategorySlugParamsRequest');

const productsByCategoryQuerySchema = z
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
    includeSubCategories: z
      .string()
      .optional()
      .transform(val => val !== 'false')
      .default(true),
  })
  .openapi('ProductsByCategoryQueryRequest');

// On-demand AI description: needs an uploaded image URL + the product title.
const aiDescriptionSchema = z
  .object({
    imageUrl: z.string().url('Invalid image URL'),
    title: z.string().trim().min(1, 'Title is required').max(200),
  })
  .openapi('AiDescriptionRequest');

// One-tap autofill: needs >=1 image; title is OPTIONAL (inferred from the image
// when absent). Each image is either an uploaded http(s) URL (edit mode / already
// persisted) or an inline `data:image/...;base64,...` URL — the create form sends
// data URLs so Generate uploads NOTHING to storage (real upload happens on Save).
const autofillImageSchema = z
  .string()
  .refine(
    v => /^https?:\/\//i.test(v) || /^data:image\/[a-z.+-]+;base64,/i.test(v),
    'Image must be an http(s) URL or a data:image base64 URL'
  );
const aiAutofillSchema = z
  .object({
    imageUrls: z
      .array(autofillImageSchema)
      .min(1, 'At least one image is required')
      .max(10),
    title: z.string().trim().max(200).optional(),
  })
  .openapi('AiAutofillRequest');

export {
  aiAutofillSchema,
  aiDescriptionSchema,
  createProductSchema,
  createProductVariantSchema,
  createProductWithDiscountValidation,
  deleteProductVariantSchema,
  productImageParamsSchema,
  productListQuerySchema,
  productParamsSchema,
  productsByCategoryIdParamsSchema,
  productsByCategoryQuerySchema,
  productsByCategorySlugParamsSchema,
  productVariantSchema,
  updateProductImagesSchema,
  updateProductSchema,
  updateProductVariantSchema,
};
