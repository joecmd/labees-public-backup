import {
  AdminBrandOwnerRevenueResponse,
  AdminBrandOwnerStatsResponse,
  AdminCustomerActivityResponse,
  AdminCustomerOrderListResponse,
  AdminCustomerParamsRequest,
  AdminCustomerResponse,
  AdminCustomerStatsResponse,
  AdminOrderIssuesQueryRequest,
  AdminOrderIssuesResponse,
  AdminOrderStatsResponse,
  AdminUserListQueryRequest,
  AdminUserListResponse,
  AdminUserStatsResponse,
  BrandOwnerListResponse,
  BrandOwnerResponse,
  CreateAdminUserRequest,
  CreateAdminUserResponse,
  CreateBrandOwnerRequest,
  CreateBrandOwnerResponse,
  UpdateAdminCustomerRequest,
  AdminUserIdParamsRequest,
  UpdateAdminUserRequest,
  AdminUserDetailResponse,
  UpdateBrandOwnerRequest,
} from './admin.models';

export interface IAdminService {
  createBrandOwner(
    data: CreateBrandOwnerRequest
  ): Promise<CreateBrandOwnerResponse>;
  updateBrandOwner(
    brandOwnerId: string,
    data: UpdateBrandOwnerRequest,
    actorId: string
  ): Promise<BrandOwnerResponse>;
  getBrandOwnerById(brandOwnerId: string): Promise<BrandOwnerResponse | null>;
  getAllBrandOwners(
    page?: number,
    limit?: number
  ): Promise<BrandOwnerListResponse>;
  deleteBrandOwner(brandOwnerId: string): Promise<boolean>;
  getAdminUsers(
    query: AdminUserListQueryRequest
  ): Promise<AdminUserListResponse>;
  getAdminUserStats(): Promise<AdminUserStatsResponse>;
  createAdminUser(
    data: CreateAdminUserRequest
  ): Promise<CreateAdminUserResponse>;
  getAdminOrderStats(period?: string): Promise<AdminOrderStatsResponse>;
  getAdminOrderIssues(
    query: AdminOrderIssuesQueryRequest
  ): Promise<AdminOrderIssuesResponse>;
  getAdminCustomer(
    params: AdminCustomerParamsRequest
  ): Promise<AdminCustomerResponse>;
  getAdminCustomerStats(
    params: AdminCustomerParamsRequest
  ): Promise<AdminCustomerStatsResponse>;
  getAdminCustomerOrders(
    params: AdminCustomerParamsRequest,
    page?: number,
    limit?: number,
    status?: string
  ): Promise<AdminCustomerOrderListResponse>;
  getAdminCustomerActivity(
    params: AdminCustomerParamsRequest
  ): Promise<AdminCustomerActivityResponse>;
  updateAdminCustomer(
    params: AdminCustomerParamsRequest,
    data: UpdateAdminCustomerRequest,
    actorId: string
  ): Promise<AdminCustomerResponse>;
  deleteAdminCustomer(params: AdminCustomerParamsRequest): Promise<boolean>;
  getAdminUser(
    params: AdminUserIdParamsRequest
  ): Promise<AdminUserDetailResponse>;
  updateAdminUser(
    params: AdminUserIdParamsRequest,
    data: UpdateAdminUserRequest,
    actorId: string
  ): Promise<AdminUserDetailResponse>;
  getBrandOwnerStats(
    brandOwnerId: string
  ): Promise<AdminBrandOwnerStatsResponse>;
  getBrandOwnerRevenue(
    brandOwnerId: string,
    period?: string
  ): Promise<AdminBrandOwnerRevenueResponse>;
}
