import type { PropertyType } from '@/entities/address.entity';

export type Coordinates = { lat: number; lng: number };

export type CreateAddressRequest = {
  city?: string;
  street?: string;
  buildingNumber?: string;
  floor?: string;
  isDefault?: boolean;
  // A confirmed map pin is required; legacy structured location fields are not.
  coordinates: Coordinates;
  zone?: string;
  apartmentNumber?: string;
  landmarks?: string;
  propertyType?: PropertyType;
  label: string;
  district?: string;
  // Reference-form fields (Stage 2.5).
  country?: string;
  area?: string;
  directions?: string;
  fullName?: string;
  phone: string;
};

type ClearableAddressField = 'buildingNumber' | 'floor' | 'directions';

export type UpdateAddressRequest = Partial<
  Omit<CreateAddressRequest, ClearableAddressField>
> & {
  [Field in ClearableAddressField]?: Exclude<
    CreateAddressRequest[Field],
    undefined
  > | null;
};

export type AddressResponse = {
  id: string;
  city?: string;
  street?: string;
  buildingNumber?: string;
  floor?: string;
  isDefault: boolean;
  coordinates?: Coordinates;
  zone?: string;
  apartmentNumber?: string;
  landmarks?: string;
  propertyType?: PropertyType;
  label?: string;
  district?: string;
  country?: string;
  area?: string;
  directions?: string;
  fullName?: string;
  phone?: string;
};

export type AddressListResponse = {
  addresses: AddressResponse[];
};

export type AddressParamsRequest = {
  addressId: string;
};
