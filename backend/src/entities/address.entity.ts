import mongoose from 'mongoose';

// Property type of a delivery address (part of the ShipBee AddressDto).
export type PropertyType = 'house' | 'villa' | 'apartment' | 'office';
export const PROPERTY_TYPES: PropertyType[] = [
  'house',
  'villa',
  'apartment',
  'office',
];

export type Address = {
  id: string;
  user: mongoose.Types.ObjectId;
  city?: string;
  street?: string;
  buildingNumber?: string;
  floor?: string;
  isDefault: boolean;
  // Location & ShipBee fields (Stage 2.1). `coordinates` is optional at the DB
  // layer so pre-migration records still load; new-address creation requires it
  // via Zod (createAddressSchema). Stored as an object; converted to ShipBee's
  // "lat,lng" string later in the delivery mapper (Stage 2.2).
  coordinates?: { lat: number; lng: number };
  zone?: string;
  apartmentNumber?: string;
  landmarks?: string;
  propertyType?: PropertyType;
  label?: string;
  district?: string;
  // Reference-form fields (Stage 2.5). `label` doubles as the "Address Name"
  // (Home/Work). `directions` is the free-text "Additional Directions".
  // `fullName`/`phone` are the per-address delivery contact.
  country?: string;
  area?: string;
  directions?: string;
  fullName?: string;
  phone?: string;
  createdAt: Date;
  updatedAt: Date;
};

const addressSchema = new mongoose.Schema<Address>(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    city: { type: String, trim: true },
    street: { type: String, trim: true },
    buildingNumber: { type: String, trim: true },
    floor: { type: String, trim: true },
    isDefault: { type: Boolean, default: false },
    // Optional at the schema layer (readability of old records); requiredness on
    // create is enforced by Zod, not Mongoose.
    coordinates: {
      type: new mongoose.Schema(
        { lat: { type: Number }, lng: { type: Number } },
        { _id: false }
      ),
    },
    zone: { type: String, trim: true },
    apartmentNumber: { type: String, trim: true },
    landmarks: { type: String, trim: true },
    propertyType: { type: String, enum: PROPERTY_TYPES },
    label: { type: String, trim: true },
    district: { type: String, trim: true },
    country: { type: String, trim: true },
    area: { type: String, trim: true },
    directions: { type: String, trim: true },
    fullName: { type: String, trim: true },
    phone: { type: String, trim: true },
  },
  { timestamps: true }
);

// Index for efficient querying by user
addressSchema.index({ user: 1 });

export const AddressModel = mongoose.model<Address>('Address', addressSchema);
