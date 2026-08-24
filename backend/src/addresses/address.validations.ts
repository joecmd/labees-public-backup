import { PROPERTY_TYPES } from '@/entities/address.entity';
import { extendZodWithOpenApi } from '@asteasolutions/zod-to-openapi';
import { z } from 'zod';

extendZodWithOpenApi(z);

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

// {lat,lng} object (stored as-is; converted to ShipBee's "lat,lng" string in the
// delivery mapper later). Ranges mirror brand.validations.ts.
const coordinatesSchema = z.object({
  lat: z.number().min(-90).max(90),
  lng: z.number().min(-180).max(180),
});

export const createAddressSchema = z
  .object({
    city: z
      .string()
      .trim()
      .min(2, 'City must be at least 2 characters')
      .max(100, 'City must not exceed 100 characters')
      .optional(),
    street: z
      .string()
      .trim()
      .min(2, 'Street must be at least 2 characters')
      .max(200, 'Street must not exceed 200 characters')
      .optional(),
    buildingNumber: z
      .string()
      .trim()
      .max(20, 'Building number must not exceed 20 characters')
      .optional(),
    floor: z
      .string()
      .trim()
      .max(10, 'Floor must not exceed 10 characters')
      .optional(),
    isDefault: z.boolean().optional().default(false),
    // A confirmed map pin is the only structured location field ShipBee needs.
    coordinates: coordinatesSchema,
    zone: z
      .string()
      .trim()
      .min(1, 'Zone is required')
      .max(100, 'Zone must not exceed 100 characters')
      .optional(),
    apartmentNumber: z
      .string()
      .trim()
      .max(20, 'Apartment number must not exceed 20 characters')
      .optional(),
    landmarks: z
      .string()
      .trim()
      .max(300, 'Landmarks must not exceed 300 characters')
      .optional(),
    propertyType: z.enum(PROPERTY_TYPES as [string, ...string[]]).optional(),
    // "Address Name" (Home/Work) — required by the reference form.
    label: z
      .string()
      .trim()
      .min(1, 'Address name is required')
      .max(50, 'Address name must not exceed 50 characters'),
    district: z
      .string()
      .trim()
      .max(100, 'District must not exceed 100 characters')
      .optional(),
    // Short-form address fields. label/phone are required; the remaining
    // legacy detail fields stay optional for clients that still collect them.
    country: z.string().trim().max(60).optional(),
    area: z
      .string()
      .trim()
      .min(1, 'Area / neighbourhood is required')
      .max(120, 'Area must not exceed 120 characters')
      .optional(),
    directions: z
      .string()
      .trim()
      .max(300, 'Directions must not exceed 300 characters')
      .optional(),
    fullName: z
      .string()
      .trim()
      .min(1, 'Full name is required')
      .max(100, 'Full name must not exceed 100 characters')
      .optional(),
    phone: z
      .string()
      .trim()
      .min(8, 'Phone number must be at least 8 characters')
      .max(20, 'Phone must not exceed 20 characters'),
  })
  .openapi('CreateAddressRequest');

export const updateAddressSchema = createAddressSchema
  .partial()
  // `.partial()` retains Zod defaults, which previously injected
  // `isDefault: false` into every unrelated update. Redeclare it without a
  // default so omitted default status is genuinely omitted from the update.
  .extend({ isDefault: z.boolean().optional() })
  .extend({
    buildingNumber: z.string().trim().max(20).nullable().optional(),
    floor: z.string().trim().max(10).nullable().optional(),
    directions: z.string().trim().max(300).nullable().optional(),
  })
  .openapi('UpdateAddressRequest');

export const addressParamsSchema = z
  .object({
    addressId: objectIdSchema,
  })
  .openapi('AddressParamsRequest');

// Admin-scoped: target a specific user's addresses
export const adminAddressUserParamsSchema = z
  .object({
    userId: objectIdSchema,
  })
  .openapi('AdminAddressUserParamsRequest');

export const adminAddressParamsSchema = z
  .object({
    userId: objectIdSchema,
    addressId: objectIdSchema,
  })
  .openapi('AdminAddressParamsRequest');
