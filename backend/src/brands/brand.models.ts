import { LocalizedContent } from '@/entities/category.entity';
import {
  BrandContact,
  BrandLocation,
  BrandSocialLink,
} from '@/entities/brand.entity';
import { User } from '@/entities/user.entity';
import { CommissionPlanType } from '@/shared/constants/commission';
import { ProductVariant } from '@/shared/constants/product';

// Request types
type CreateBrandRequest = {
  name: LocalizedContent;
  description?: LocalizedContent;
  imageUrl?: string;
  logoUrl?: string;
  coverUrl?: string;
  categoryIds?: string[];
  contact?: BrandContact;
  location?: BrandLocation;
  socialLinks?: BrandSocialLink[];
  // Required at creation: the vendor's commission plan (tier). The service
  // resolves it to `commissionRate` on the brand.
  commissionPlan: CommissionPlanType;
};

type UpdateBrandRequest = Partial<CreateBrandRequest>;

type UpdateBrandPayoutDetailsRequest = {
  bankName: string;
  accountName: string;
  iban?: string;
  fawranNumber?: string;
};

type BrandPayoutDetailsResponse = {
  bankName?: string;
  accountName?: string;
  iban?: string;
  fawranNumber?: string;
  verified: boolean;
  updatedAt?: Date;
};

type CreateBrandMemberRequest = Pick<
  User,
  'fullName' | 'email' | 'password' | 'gender' | 'dob' | 'phoneNumber'
> & { confirmPassword: string };

type UpdateBrandMemberRequest = Partial<
  Pick<User, 'fullName' | 'email' | 'gender' | 'dob' | 'phoneNumber'>
>;

type CreateSectionRequest = {
  title: string;
  description?: string;
  productIds?: string[];
  displayOrder?: number;
  isActive?: boolean;
};

type UpdateSectionRequest = Partial<CreateSectionRequest>;

// Response types
type BrandBriefResponse = {
  id: string;
  name: LocalizedContent | string;
  description?: LocalizedContent | string;
  imageUrl?: string;
  logoUrl?: string;
  coverUrl?: string;
  contact?: BrandContact;
  location?: BrandLocation;
  socialLinks?: BrandSocialLink[];
  owner: string;
  commissionPlan?: CommissionPlanType;
  commissionRate?: number;
  createdAt: Date;
  updatedAt: Date;
};

type BrandDetailedResponse = {
  id: string;
  name: LocalizedContent | string;
  description?: LocalizedContent | string;
  imageUrl?: string;
  logoUrl?: string;
  coverUrl?: string;
  contact?: BrandContact;
  location?: BrandLocation;
  socialLinks?: BrandSocialLink[];
  owner: {
    id: string;
    fullName: string;
    email: string;
    role: string;
  };
  commissionPlan?: CommissionPlanType;
  commissionRate?: number;
  couponsEnabled?: boolean;
  createdAt: Date;
  updatedAt: Date;
};

// Legacy type for backwards compatibility
type BrandResponse = BrandBriefResponse;

type BrandWithCategoriesResponse = {
  brand: BrandDetailedResponse;
  categories: Array<{
    id: string;
    slug: string;
    content: LocalizedContent | string; // Can be localized object or flattened string
    productCount: number;
  }>;
};

type BrandProductsResponse = {
  products: Array<{
    id: string;
    name: LocalizedContent | string;
    description?: LocalizedContent | string;
    originalPrice: number;
    discount?: number;
    discountType?: string;
    imagePaths: string[];
    variants?: ProductVariant[];
    category: {
      id: string;
      slug: string;
      content: LocalizedContent | string;
    };
    brand: {
      id: string;
      name: LocalizedContent | string;
      description?: LocalizedContent | string;
    };
    createdAt: Date;
    updatedAt: Date;
  }>;
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
};

type CreateBrandResponse = {
  brand: BrandResponse;
};

type BrandListResponse = {
  brands: BrandResponse[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
};

type BrandMemberResponse = Pick<
  User,
  | 'id'
  | 'fullName'
  | 'email'
  | 'gender'
  | 'phoneNumber'
  | 'dob'
  | 'role'
  | 'createdAt'
  | 'updatedAt'
>;

type CreateBrandMemberResponse = {
  brandMember: BrandMemberResponse;
};

type BrandMemberListResponse = {
  brandMembers: BrandMemberResponse[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
};

type SectionResponse = {
  id: string;
  title: string;
  description?: string;
  productIds: string[];
  displayOrder: number;
  isActive: boolean;
  createdAt: Date;
  updatedAt: Date;
};

type BrandIssuesResponse = {
  issues: Array<{
    id: string;
    ticketNumber: string;
    type: string;
    status: string;
    orderId: string;
    trackingId: string;
    productName?: string;
    orderCreatedAt: string;
    customer: {
      id: string;
      fullName: string;
    };
    createdAt: string;
  }>;
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
};

// Params types
type BrandParamsRequest = {
  brandId: string;
};

type BrandMemberParamsRequest = {
  brandId: string;
  memberId: string;
};

type SectionParamsRequest = {
  brandId: string;
  sectionId: string;
};

// Brand products request options
type BrandProductsRequestOptions = {
  categoryId?: string;
  categorySlug?: string;
  page?: number;
  limit?: number;
  localized?: boolean;
  locale?: string;
  search?: string;
  /** Admin-only callers may inspect a brand before onboarding is complete. */
  includeUnpublished?: boolean;
};

type BrandIssuesQueryRequest = {
  page?: number;
  limit?: number;
  status?: string;
  type?: string;
  search?: string;
};

export type {
  BrandBriefResponse,
  BrandDetailedResponse,
  BrandListResponse,
  BrandMemberListResponse,
  BrandMemberParamsRequest,
  BrandMemberResponse,
  BrandParamsRequest,
  BrandProductsRequestOptions,
  BrandProductsResponse,
  BrandResponse,
  BrandWithCategoriesResponse,
  CreateBrandMemberRequest,
  CreateBrandMemberResponse,
  CreateBrandRequest,
  CreateBrandResponse,
  UpdateBrandMemberRequest,
  UpdateBrandRequest,
  UpdateBrandPayoutDetailsRequest,
  BrandPayoutDetailsResponse,
  CreateSectionRequest,
  UpdateSectionRequest,
  SectionResponse,
  SectionParamsRequest,
  BrandIssuesQueryRequest,
  BrandIssuesResponse,
};
