import {
  BrandListResponse,
  BrandMemberListResponse,
  BrandMemberResponse,
  BrandProductsResponse,
  BrandPayoutDetailsResponse,
  BrandResponse,
  BrandWithCategoriesResponse,
  CreateBrandMemberRequest,
  CreateBrandMemberResponse,
  CreateBrandRequest,
  CreateBrandResponse,
  UpdateBrandMemberRequest,
  UpdateBrandRequest,
  UpdateBrandPayoutDetailsRequest,
} from './brand.models';

export interface IBrandService {
  createBrand(
    ownerId: string,
    data: CreateBrandRequest
  ): Promise<CreateBrandResponse>;
  updateBrand(
    brandId: string,
    ownerId: string,
    data: UpdateBrandRequest,
    adminOverride?: boolean
  ): Promise<BrandResponse>;
  getPayoutDetails(ownerId: string): Promise<BrandPayoutDetailsResponse | null>;
  updatePayoutDetails(
    ownerId: string,
    data: UpdateBrandPayoutDetailsRequest
  ): Promise<BrandPayoutDetailsResponse>;
  getBrandById(
    brandId: string,
    locale?: string,
    localized?: boolean
  ): Promise<BrandResponse | null>;
  getBrandByOwnerId(
    ownerId: string,
    locale?: string,
    localized?: boolean
  ): Promise<BrandResponse | null>;
  getAllBrands(
    page?: number,
    limit?: number,
    locale?: string,
    localized?: boolean
  ): Promise<BrandListResponse>;
  deleteBrand(brandId: string, ownerId: string): Promise<boolean>;
  getBrandWithCategories(
    brandId: string,
    localized?: boolean,
    locale?: string
  ): Promise<BrandWithCategoriesResponse | null>;
  getBrandProducts(
    brandId: string,
    options?: {
      categoryId?: string;
      categorySlug?: string;
      page?: number;
      limit?: number;
      localized?: boolean;
      locale?: string;
      search?: string;
      includeUnpublished?: boolean;
    }
  ): Promise<BrandProductsResponse>;
}

export interface IBrandMemberService {
  createBrandMember(
    brandId: string,
    data: CreateBrandMemberRequest
  ): Promise<CreateBrandMemberResponse>;
  updateBrandMember(
    memberId: string,
    brandId: string,
    data: UpdateBrandMemberRequest
  ): Promise<BrandMemberResponse>;
  getBrandMemberById(
    memberId: string,
    brandId: string
  ): Promise<BrandMemberResponse | null>;
  getBrandMembers(
    brandId: string,
    page?: number,
    limit?: number
  ): Promise<BrandMemberListResponse>;
  deleteBrandMember(memberId: string, brandId: string): Promise<boolean>;
}
