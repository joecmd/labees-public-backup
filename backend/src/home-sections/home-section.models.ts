import type {
  HomeSectionEntityType,
  HomeSectionType,
} from '@/entities/home-section.entity';
import type { ProductVariant } from '@/shared/constants/product';

export type CreateHomeSectionEntryRequest = {
  section: HomeSectionType;
  entityId: string;
  imageUrl?: string;
  isActive?: boolean;
  order?: number;
};

export type UpdateHomeSectionEntryRequest =
  Partial<CreateHomeSectionEntryRequest>;

export type ToggleHomeSectionEntryRequest = {
  isActive: boolean;
};

export type ReorderHomeSectionEntriesRequest = {
  items: Array<{
    id: string;
    order: number;
  }>;
};

export type HomeSectionEntryParamsRequest = {
  entryId: string;
};

export type HomeSectionAdminListQueryRequest = {
  page?: number;
  limit?: number;
  section?: HomeSectionType;
  isActive?: boolean;
};

export type HomeSectionBrandResponse = {
  id: string;
  name: string;
  description?: string;
  imageUrl?: string;
  logoUrl?: string;
  coverUrl?: string;
  createdAt: Date;
  updatedAt: Date;
};

export type HomeSectionProductResponse = {
  id: string;
  name: string;
  description?: string;
  originalPrice: number;
  discount?: number;
  discountType?: string;
  price: number;
  deliveryTime?: string;
  deliveryNotes?: string;
  minOrderQty?: number;
  maxOrderQty?: number;
  madeToOrder?: boolean;
  measurementFields?: string[];
  sizeGuideUrl?: string;
  labels: string[];
  imagePaths: string[];
  imageUrl?: string;
  variants?: ProductVariant[];
  brand: {
    id: string;
    name: string;
    description?: string;
    imageUrl?: string;
    logoUrl?: string;
  };
  category: {
    id: string;
    slug: string;
    content: string;
  };
  createdAt: Date;
  updatedAt: Date;
};

export type HomeSectionEntryResponse = {
  id: string;
  section: HomeSectionType;
  entityType: HomeSectionEntityType;
  entityId: string;
  imageUrl: string | null;
  isActive: boolean;
  order: number;
  brand?: HomeSectionBrandResponse;
  product?: HomeSectionProductResponse;
  createdAt: Date;
  updatedAt: Date;
};

export type HomeSectionsPublicResponse = {
  curatedCampaign: HomeSectionEntryResponse[];
  popularBrands: HomeSectionEntryResponse[];
  hotPicks: HomeSectionEntryResponse[];
  latestDrops: HomeSectionEntryResponse[];
  availableNow: HomeSectionEntryResponse[];
  shopTheLook: HomeSectionEntryResponse[];
};

export type HomeSectionAdminListResponse = {
  entries: HomeSectionEntryResponse[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
};
