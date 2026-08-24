import { extendZodWithOpenApi } from '@asteasolutions/zod-to-openapi';
import { z } from 'zod';

extendZodWithOpenApi(z);

const objectIdSchema = z
  .string()
  .regex(/^[0-9a-fA-F]{24}$/, 'Invalid ObjectId format');

// Older app builds serialized an unused optional coupon as null. Normalize
// null/blank to absent so a checkout without a coupon cannot fail validation.
const optionalCouponCodeSchema = z.preprocess(
  value => (value == null || value === '' ? undefined : value),
  z.string().trim().min(1).max(24).optional()
);

const shippingAddressSchema = z.object({
  fullName: z.string().min(1, 'Full name is required').max(100),
  street: z.string().min(1, 'Street is required').max(200),
  city: z.string().min(1, 'City is required').max(100),
  postalCode: z.string().min(1, 'Postal code is required').max(20),
  country: z.string().min(2, 'Country is required').max(3),
  phone: z
    .string()
    .trim()
    // Qatar local numbers are eight digits; international forms remain valid.
    .min(8, 'Phone number must be at least 8 characters')
    .max(20),
  // Required for the immutable ShipBee drop-off snapshot. New address creation
  // already requires these; checkout enforces them so a vendor never reaches
  // Ready for Delivery with an unbookable order.
  coordinates: z.object({
    lat: z.number().min(-90).max(90),
    lng: z.number().min(-180).max(180),
  }),
  zone: z.string().min(1).max(100).optional(),
  buildingNumber: z.string().min(1).max(20).optional(),
  floor: z.string().max(20).optional(),
  apartmentNumber: z.string().max(20).optional(),
  landmarks: z.string().max(300).optional(),
  district: z.string().max(100).optional(),
  label: z.string().max(50).optional(),
});

export const checkoutSchema = z
  .object({
    brandId: objectIdSchema,
    shippingAddress: shippingAddressSchema,
    acceptPriceChanges: z.boolean().optional().default(false),
    couponCode: optionalCouponCodeSchema,
  })
  .openapi('CheckoutRequest');

export const checkoutQuoteSchema = z
  .object({
    brandId: objectIdSchema,
    couponCode: optionalCouponCodeSchema,
  })
  .openapi('CheckoutQuoteRequest');
