import {
  DashboardPeriodType,
  DashboardStatusType,
} from '@/shared/constants/dashboard';
import { OrderStatusType } from '@/shared/constants/orders';
import { User } from '@/entities/user.entity';

// Request types
type CreateBrandOwnerRequest = Pick<
  User,
  'fullName' | 'email' | 'password' | 'gender' | 'dob' | 'phoneNumber'
> & { confirmPassword: string };

type UpdateBrandOwnerRequest = Partial<
  Pick<User, 'fullName' | 'email' | 'gender' | 'dob' | 'phoneNumber'>
>;

// Response types
type BrandOwnerResponse = Pick<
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
> & {
  brandId?: string | null;
  brand?: {
    id: string;
    name: string;
    couponsEnabled: boolean;
  } | null;
};

type CreateBrandOwnerResponse = {
  brandOwner: BrandOwnerResponse;
};

type BrandOwnerListResponse = {
  brandOwners: BrandOwnerResponse[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
};

// Params types
type BrandOwnerParamsRequest = {
  brandOwnerId: string;
};

type AdminDashboardQueryRequest = {
  period?: DashboardPeriodType;
};

type AdminDashboardStatusBreakdown = {
  status: DashboardStatusType;
  count: number;
};

type AdminVendorCommissionRow = {
  brandId: string;
  brandName: string;
  commissionRate: number;
  orders: number;
  gross: number;
  platformProfit: number;
  payoutOwed: number;
};

type AdminDashboardStatsResponse = {
  period: DashboardPeriodType;
  // Active month for the stat cards, `YYYY-MM` (current month unless a month
  // was picked). Cards are scoped to this single month; chart stays 12mo.
  month: string;
  totalUsers: number;
  totalOrders: number;
  totalRevenue: number;
  totalPlatformProfit: number;
  totalOwedToVendors: number;
  totalShipping: number;
  activeVendors: number;
  statusBreakdown: AdminDashboardStatusBreakdown[];
  vendorBreakdown: AdminVendorCommissionRow[];
};

type AdminDashboardSalesChartPoint = {
  date: string;
  sales: number;
  orderCount: number;
};

type AdminDashboardSalesChartResponse = {
  period: DashboardPeriodType;
  data: AdminDashboardSalesChartPoint[];
};

type AdminOrderParamsRequest = {
  orderId: string;
};

type AdminOrderListQueryRequest = {
  page?: number;
  limit?: number;
  status?: OrderStatusType;
  search?: string;
  sort?: string;
};

type AdminOrderListItemResponse = {
  id: string;
  trackingId: string;
  status: OrderStatusType;
  total: number;
  createdAt: string;
  brand: {
    id: string;
    name: string;
  };
  customer: {
    id: string;
    fullName: string;
    email: string;
    phone: string;
  };
  itemCount: number;
};

type AdminOrderListResponse = {
  orders: AdminOrderListItemResponse[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
};

type AdminOrderTimelineItem = {
  status: OrderStatusType;
  timestamp: string;
};

type AdminOrderDetailsResponse = {
  id: string;
  trackingId: string;
  status: OrderStatusType;
  subtotal: number;
  shippingCost: number;
  freeShippingCouponCode?: string;
  total: number;
  estimatedDeliveryDate?: string;
  adminNotes: Array<{
    text: string;
    adminId: string;
    adminName: string;
    createdAt: string;
  }>;
  createdAt: string;
  updatedAt: string;
  brand: {
    id: string;
    name: string;
  };
  customer: {
    id: string;
    fullName: string;
    email: string;
    phone: string;
  };
  shippingAddress: {
    fullName: string;
    street: string;
    city: string;
    postalCode: string;
    country: string;
    phone: string;
  };
  items: {
    product: {
      id: string;
      name: string;
      imagePath: string;
    };
    variantDetails?: {
      size?: string;
      color?: string;
      colorHex?: string;
    };
    quantity: number;
    priceAtPurchase: number;
    lineTotal: number;
  }[];
  timeline: AdminOrderTimelineItem[];
};

type AdminUpdateOrderStatusRequest = {
  status: OrderStatusType;
};

type AdminAddOrderNoteRequest = {
  text: string;
};

type AdminUpdateOrderStatusResponse = {
  orderId: string;
  previousStatus: OrderStatusType;
  newStatus: OrderStatusType;
};

type AdminSettingsResponse = {
  shippingFee: number;
  supportPhone: string;
  supportEmail: string;
  paymentMethods?: Array<{
    type: string;
    enabled: boolean;
  }>;
  notifications?: {
    channels?: {
      email?: boolean;
      push?: boolean;
      sms?: boolean;
    };
    templates?: {
      orderConfirmation?: boolean;
      statusUpdate?: boolean;
    };
  };
  updatedAt: string;
};

type UpdateAdminSettingsRequest = Partial<
  Pick<
    AdminSettingsResponse,
    | 'shippingFee'
    | 'supportPhone'
    | 'supportEmail'
    | 'paymentMethods'
    | 'notifications'
  >
>;

type AdminUserListQueryRequest = {
  page?: number;
  limit?: number;
  role?: string;
  search?: string;
  sort?: string;
};

type AdminUserBriefResponse = Pick<
  User,
  | 'id'
  | 'fullName'
  | 'email'
  | 'phoneNumber'
  | 'role'
  | 'isSuspended'
  | 'accountStatus'
  | 'createdAt'
>;

type AdminUserListResponse = {
  users: AdminUserBriefResponse[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
};

type AdminUserStatsResponse = {
  totalCustomers: number;
  totalBrandOwners: number;
  totalAdmins: number;
  suspendedUsers: number;
  newRegistrations: number;
  growthPercentage: number;
};

type CreateAdminUserRequest = Pick<
  User,
  'fullName' | 'email' | 'password' | 'gender' | 'dob' | 'phoneNumber' | 'role'
> & { confirmPassword: string };

type CreateAdminUserResponse = {
  user: Pick<User, 'id' | 'fullName' | 'email' | 'role' | 'createdAt'>;
};

type AdminOrderStatsResponse = {
  ordersByStatus: Record<string, number>;
  averageOrderValue: number;
  totalRevenue: number;
  comparison: {
    previousPeriodRevenue: number;
    growthPercentage: number;
  };
};

type AdminOrderIssuesQueryRequest = {
  page?: number;
  limit?: number;
  status?: string;
  type?: string;
  search?: string;
};

type AdminOrderIssueListItem = {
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
};

type AdminOrderIssuesResponse = {
  issues: AdminOrderIssueListItem[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
};

type AdminCustomerParamsRequest = {
  customerId: string;
};

type AdminCustomerResponse = {
  id: string;
  fullName: string;
  email: string;
  phoneNumber: string;
  gender: string;
  dob: Date;
  avatarUrl?: string;
  totalOrders: number;
  totalSpent: number;
  createdAt: Date;
  updatedAt: Date;
};

type AdminCustomerStatsResponse = {
  ordersByStatus: Record<string, number>;
  avgOrderValue: number;
  totalReturns: number;
};

type AdminCustomerOrderListResponse = {
  orders: Array<{
    id: string;
    trackingId: string;
    status: OrderStatusType;
    total: number;
    brand: {
      id: string;
      name: string;
    };
    itemCount: number;
    createdAt: string;
  }>;
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
};

type AdminCustomerActivityResponse = {
  activities: Array<{
    type: 'order_placed' | 'review_added';
    description: string;
    timestamp: string;
  }>;
};

type UpdateAdminCustomerRequest = Partial<
  Pick<User, 'fullName' | 'email' | 'phoneNumber' | 'gender' | 'dob'>
>;

// Generic admin-users endpoints (PUT/GET /admin/users/:userId). Role-agnostic
// (admin or customer). `password` is an optional reset. No phone/gender/dob —
// admins don't carry those.
type AdminUserIdParamsRequest = {
  userId: string;
};

type UpdateAdminUserRequest = Partial<
  Pick<User, 'fullName' | 'email' | 'password' | 'role'>
>;

type AdminUserDetailResponse = {
  id: string;
  fullName: string;
  email: string;
  role: string;
  isSuspended: boolean;
  accountStatus: User['accountStatus'];
  suspendedAt?: Date;
  suspensionReason?: string;
  phoneNumber?: string;
  gender?: string;
  dob?: Date;
  createdAt: Date;
  updatedAt: Date;
};

type AdminUserSuspensionRequest = {
  suspended: boolean;
  reason?: string;
};

type AdminUserAuditResponse = Array<{
  id: string;
  action: string;
  actorId: string;
  actorName: string;
  details?: Record<string, unknown>;
  createdAt: Date;
}>;

type AdminBrandOwnerStatsResponse = {
  totalOrders: number;
  totalRevenue: number;
  totalProducts: number;
  avgRating: number;
  returnCount: number;
};

type AdminBrandOwnerRevenueResponse = {
  period: DashboardPeriodType;
  data: Array<{ date: string; revenue: number; orderCount: number }>;
};

export type {
  AdminDashboardQueryRequest,
  AdminDashboardSalesChartResponse,
  AdminDashboardStatsResponse,
  AdminOrderDetailsResponse,
  AdminOrderIssuesQueryRequest,
  AdminOrderIssuesResponse,
  AdminOrderListQueryRequest,
  AdminOrderListResponse,
  AdminOrderParamsRequest,
  AdminOrderStatsResponse,
  AdminUserBriefResponse,
  AdminUserListQueryRequest,
  AdminUserListResponse,
  AdminUserStatsResponse,
  AdminCustomerActivityResponse,
  AdminCustomerOrderListResponse,
  AdminCustomerParamsRequest,
  AdminCustomerResponse,
  AdminCustomerStatsResponse,
  AdminBrandOwnerStatsResponse,
  AdminBrandOwnerRevenueResponse,
  CreateAdminUserRequest,
  CreateAdminUserResponse,
  AdminSettingsResponse,
  AdminUpdateOrderStatusRequest,
  AdminUpdateOrderStatusResponse,
  AdminAddOrderNoteRequest,
  BrandOwnerListResponse,
  BrandOwnerParamsRequest,
  BrandOwnerResponse,
  CreateBrandOwnerRequest,
  CreateBrandOwnerResponse,
  UpdateAdminCustomerRequest,
  AdminUserIdParamsRequest,
  UpdateAdminUserRequest,
  AdminUserDetailResponse,
  AdminUserSuspensionRequest,
  AdminUserAuditResponse,
  UpdateAdminSettingsRequest,
  UpdateBrandOwnerRequest,
};
