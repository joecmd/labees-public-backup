import {
  BrandModel,
  IssueModel,
  OrderModel,
  ProductModel,
  ProductReviewModel,
  UserModel,
  UserAuditModel,
  UserAuditActions,
} from '@/entities';
import {
  DashboardPeriod,
  DashboardPeriodType,
} from '@/shared/constants/dashboard';
import { OrderStatus } from '@/shared/constants/orders';
import { UserRoles } from '@/shared/constants/user';
import ApiError from '@/shared/errors/api-error';
import {
  getBucketKey,
  getChartKeysForPeriod,
  getDateRangeForPeriod,
} from '@/shared/utils';
import { Types } from 'mongoose';
import { IAdminService } from './admin.interfaces';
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
  AdminUserBriefResponse,
  AdminUserListQueryRequest,
  AdminUserListResponse,
  AdminUserStatsResponse,
  AdminUserAuditResponse,
  AdminUserSuspensionRequest,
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

class AdminService implements IAdminService {
  async createBrandOwner(
    data: CreateBrandOwnerRequest
  ): Promise<CreateBrandOwnerResponse> {
    try {
      // Check if user already exists
      const existingUser = await UserModel.findOne({ email: data.email });
      if (existingUser) {
        throw new ApiError('User with this email already exists', 409);
      }

      // Create brand owner with specific role
      const userData = {
        ...data,
        role: UserRoles.BRAND_OWNER,
      };

      // Remove confirmPassword before saving
      const { ...userDataToSave } = userData;

      const brandOwner = new UserModel(userDataToSave);
      const savedBrandOwner = await brandOwner.save();

      return {
        brandOwner: await this.formatBrandOwnerResponse(savedBrandOwner),
      };
    } catch (error) {
      if (error instanceof ApiError) {
        throw error;
      }
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to create brand owner: ${errorMessage}`, 500);
    }
  }

  async updateBrandOwner(
    brandOwnerId: string,
    data: UpdateBrandOwnerRequest,
    actorId: string
  ): Promise<BrandOwnerResponse> {
    try {
      const updatedBrandOwner = await UserModel.findOneAndUpdate(
        { _id: new Types.ObjectId(brandOwnerId), role: UserRoles.BRAND_OWNER },
        data,
        { new: true, runValidators: true }
      );

      if (!updatedBrandOwner) {
        throw new ApiError('Brand owner not found', 404);
      }

      await UserAuditModel.create({
        user: updatedBrandOwner._id,
        actor: new Types.ObjectId(actorId),
        action: UserAuditActions.PROFILE_UPDATED,
        details: { fields: Object.keys(data) },
      });

      return await this.formatBrandOwnerResponse(updatedBrandOwner);
    } catch (error) {
      if (error instanceof ApiError) {
        throw error;
      }
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to update brand owner: ${errorMessage}`, 500);
    }
  }

  async getBrandOwnerById(
    brandOwnerId: string
  ): Promise<BrandOwnerResponse | null> {
    try {
      const brandOwner = await UserModel.findOne({
        _id: new Types.ObjectId(brandOwnerId),
        role: UserRoles.BRAND_OWNER,
      });

      return brandOwner
        ? await this.formatBrandOwnerResponse(brandOwner)
        : null;
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to get brand owner: ${errorMessage}`, 500);
    }
  }

  async getAllBrandOwners(
    page: number = 1,
    limit: number = 10
  ): Promise<BrandOwnerListResponse> {
    try {
      const skip = (page - 1) * limit;

      const [brandOwners, total] = await Promise.all([
        UserModel.find({ role: UserRoles.BRAND_OWNER })
          .sort({ createdAt: -1 })
          .skip(skip)
          .limit(limit),
        UserModel.countDocuments({ role: UserRoles.BRAND_OWNER }),
      ]);

      const totalPages = Math.ceil(total / limit);

      const formattedBrandOwners = await Promise.all(
        brandOwners.map(brandOwner => this.formatBrandOwnerResponse(brandOwner))
      );

      return {
        brandOwners: formattedBrandOwners,
        pagination: {
          page,
          limit,
          total,
          totalPages,
        },
      };
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to get brand owners: ${errorMessage}`, 500);
    }
  }

  async deleteBrandOwner(brandOwnerId: string): Promise<boolean> {
    try {
      const result = await UserModel.findOneAndDelete({
        _id: new Types.ObjectId(brandOwnerId),
        role: UserRoles.BRAND_OWNER,
      });
      return !!result;
    } catch (error) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to delete brand owner: ${errorMessage}`, 500);
    }
  }

  private async formatBrandOwnerResponse(brandOwner: {
    _id: any;
    fullName: string;
    email: string;
    gender: string;
    phoneNumber: string;
    dob: Date;
    role: string;
    createdAt: Date;
    updatedAt: Date;
  }): Promise<BrandOwnerResponse> {
    const brand = await BrandModel.findOne({
      owner: new Types.ObjectId(brandOwner._id),
    })
      .select({ _id: 1, name: 1, couponsEnabled: 1 })
      .lean<{
        _id: Types.ObjectId;
        name?: { en?: { name?: string }; ar?: { name?: string } };
        couponsEnabled?: boolean;
      } | null>();
    const brandName =
      brand?.name?.en?.name ||
      brand?.name?.ar?.name ||
      (brand ? 'Unknown brand' : null);
    return {
      id: brandOwner._id.toString(),
      fullName: brandOwner.fullName,
      email: brandOwner.email,
      gender: brandOwner.gender as any,
      phoneNumber: brandOwner.phoneNumber,
      dob: brandOwner.dob,
      role: brandOwner.role as any,
      brandId: brand?._id.toString() || null,
      brand: brand
        ? {
            id: brand._id.toString(),
            name: brandName || 'Unknown brand',
            couponsEnabled: brand.couponsEnabled ?? false,
          }
        : null,
      createdAt: brandOwner.createdAt,
      updatedAt: brandOwner.updatedAt,
    };
  }

  async getAdminUsers(
    query: AdminUserListQueryRequest
  ): Promise<AdminUserListResponse> {
    const page = query.page || 1;
    const limit = query.limit || 10;
    const skip = (page - 1) * limit;

    const managedRoles = [
      UserRoles.CUSTOMER,
      UserRoles.BRAND_OWNER,
      UserRoles.ADMIN,
    ];
    const filter: Record<string, unknown> = {
      role: { $in: managedRoles },
    };
    if (query.role) {
      filter.role = query.role;
    }

    if (query.search) {
      const regex = new RegExp(query.search, 'i');
      filter.$or = [
        { fullName: regex },
        { email: regex },
        { phoneNumber: regex },
      ];
    }

    let sortOption: Record<string, 1 | -1> = { createdAt: -1 };
    if (query.sort) {
      const [field, order] = query.sort.split('_');
      if (field && order) {
        sortOption = { [field]: order === 'asc' ? 1 : -1 };
      }
    }

    const [users, total] = await Promise.all([
      UserModel.find(filter)
        .select({
          fullName: 1,
          email: 1,
          phoneNumber: 1,
          role: 1,
          isSuspended: 1,
          accountStatus: 1,
          createdAt: 1,
        })
        .sort(sortOption)
        .skip(skip)
        .limit(limit)
        .lean<
          Array<{
            _id: Types.ObjectId;
            fullName: string;
            email: string;
            phoneNumber: string;
            role: string;
            isSuspended?: boolean;
            accountStatus?: 'pending' | 'active' | 'rejected';
            createdAt: Date;
          }>
        >(),
      UserModel.countDocuments(filter),
    ]);

    return {
      users: users.map(user => ({
        id: user._id.toString(),
        fullName: user.fullName,
        email: user.email,
        phoneNumber: user.phoneNumber,
        role: user.role as AdminUserBriefResponse['role'],
        isSuspended: user.isSuspended ?? false,
        accountStatus: user.accountStatus ?? 'active',
        createdAt: user.createdAt,
      })),
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async getAdminUserStats(): Promise<AdminUserStatsResponse> {
    const managedRoles = [
      UserRoles.CUSTOMER,
      UserRoles.BRAND_OWNER,
      UserRoles.ADMIN,
    ];
    const now = new Date();
    const startOfMonth = new Date(now.getFullYear(), now.getMonth(), 1);
    const startOfPreviousMonth = new Date(
      now.getFullYear(),
      now.getMonth() - 1,
      1
    );

    const [
      totalCustomers,
      totalBrandOwners,
      totalAdmins,
      suspendedUsers,
      currentRegistrations,
      previousRegistrations,
    ] = await Promise.all([
      UserModel.countDocuments({ role: UserRoles.CUSTOMER }),
      UserModel.countDocuments({ role: UserRoles.BRAND_OWNER }),
      UserModel.countDocuments({ role: UserRoles.ADMIN }),
      UserModel.countDocuments({
        role: { $in: managedRoles },
        isSuspended: true,
      }),
      UserModel.countDocuments({
        role: {
          $in: [UserRoles.CUSTOMER, UserRoles.BRAND_OWNER, UserRoles.ADMIN],
        },
        createdAt: { $gte: startOfMonth },
      }),
      UserModel.countDocuments({
        role: {
          $in: [UserRoles.CUSTOMER, UserRoles.BRAND_OWNER, UserRoles.ADMIN],
        },
        createdAt: { $gte: startOfPreviousMonth, $lt: startOfMonth },
      }),
    ]);

    const growthPercentage = previousRegistrations
      ? Number(
          (
            ((currentRegistrations - previousRegistrations) /
              previousRegistrations) *
            100
          ).toFixed(1)
        )
      : currentRegistrations > 0
        ? 100
        : 0;

    return {
      totalCustomers,
      totalBrandOwners,
      totalAdmins,
      suspendedUsers,
      newRegistrations: currentRegistrations,
      growthPercentage,
    };
  }

  async createAdminUser(
    data: CreateAdminUserRequest
  ): Promise<CreateAdminUserResponse> {
    const existingUser = await UserModel.findOne({ email: data.email });
    if (existingUser) {
      throw new ApiError('User with this email already exists', 409);
    }

    if (data.role === UserRoles.SUPER_ADMIN) {
      throw new ApiError('Cannot create super_admin users', 403);
    }

    const { ...userData } = data;

    const user = await UserModel.create(userData);
    await user.save();

    return {
      user: {
        id: user.id,
        fullName: user.fullName,
        email: user.email,
        role: user.role,
        createdAt: user.createdAt,
      },
    };
  }

  async getAdminOrderStats(
    period: string = DashboardPeriod.MONTHLY
  ): Promise<AdminOrderStatsResponse> {
    const dashboardPeriod = period as DashboardPeriodType;
    const { startDate, endDate } = getDateRangeForPeriod(dashboardPeriod);

    const previousRangeEnd = new Date(startDate.getTime() - 1);
    const previousRangeStart = new Date(
      startDate.getTime() - (endDate.getTime() - startDate.getTime()) - 1
    );

    const [orders, deliveredOrders, previousDeliveredOrders] =
      await Promise.all([
        OrderModel.find({ createdAt: { $gte: startDate, $lte: endDate } }).lean<
          Array<{ status: string; total: number }>
        >(),
        OrderModel.find({
          status: OrderStatus.DELIVERED,
          createdAt: { $gte: startDate, $lte: endDate },
        }).lean<Array<{ total: number }>>(),
        OrderModel.find({
          status: OrderStatus.DELIVERED,
          createdAt: { $gte: previousRangeStart, $lte: previousRangeEnd },
        }).lean<Array<{ total: number }>>(),
      ]);

    const ordersByStatus: Record<string, number> = {
      [OrderStatus.PENDING]: 0,
      [OrderStatus.PREPARING]: 0,
      [OrderStatus.OUT_FOR_DELIVERY]: 0,
      [OrderStatus.DELIVERED]: 0,
      [OrderStatus.CANCELLED]: 0,
      [OrderStatus.CANCELLATION_REQUESTED]: 0,
    };

    for (const order of orders) {
      ordersByStatus[order.status] = (ordersByStatus[order.status] || 0) + 1;
    }

    const totalRevenue = deliveredOrders.reduce(
      (sum, order) => sum + (order.total || 0),
      0
    );
    const averageOrderValue = orders.length
      ? Number(
          (
            orders.reduce((sum, order) => sum + (order.total || 0), 0) /
            orders.length
          ).toFixed(2)
        )
      : 0;

    const previousRevenue = previousDeliveredOrders.reduce(
      (sum, order) => sum + (order.total || 0),
      0
    );
    const growthPercentage = previousRevenue
      ? Number(
          (((totalRevenue - previousRevenue) / previousRevenue) * 100).toFixed(
            1
          )
        )
      : totalRevenue > 0
        ? 100
        : 0;

    return {
      ordersByStatus,
      averageOrderValue,
      totalRevenue,
      comparison: {
        previousPeriodRevenue: Number(previousRevenue.toFixed(2)),
        growthPercentage,
      },
    };
  }

  async getAdminOrderIssues(
    query: AdminOrderIssuesQueryRequest
  ): Promise<AdminOrderIssuesResponse> {
    const page = query.page || 1;
    const limit = query.limit || 10;
    const skip = (page - 1) * limit;

    const filter: Record<string, unknown> = {};
    if (query.status) filter.status = query.status;
    if (query.type) filter.type = query.type;

    // If searching, narrow down to matching issues by ticketNumber,
    // or to issues whose order matches by trackingId or customer fullName
    if (query.search) {
      const regex = new RegExp(query.search, 'i');

      // Find orders matching by trackingId or customer name
      const matchedCustomers = await UserModel.find({ fullName: regex })
        .select({ _id: 1 })
        .lean<Array<{ _id: Types.ObjectId }>>();
      const customerIds = matchedCustomers.map(c => c._id);

      const matchedOrderFilter: Record<string, unknown> = {};
      matchedOrderFilter.$or = [
        { trackingId: regex },
        { 'items.productSnapshot.name': regex },
        ...(customerIds.length ? [{ customer: { $in: customerIds } }] : []),
      ];
      const matchedOrders = await OrderModel.find(matchedOrderFilter)
        .select({ _id: 1 })
        .lean<Array<{ _id: Types.ObjectId }>>();
      const matchedOrderIds = matchedOrders.map(o => o._id);

      // Match issues by ticketNumber OR by belonging to a matching order
      filter.$or = [
        { ticketNumber: regex },
        ...(matchedOrderIds.length
          ? [{ orderId: { $in: matchedOrderIds } }]
          : []),
      ];
    }

    const [issues, total] = await Promise.all([
      IssueModel.find(filter)
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit)
        .lean<
          Array<{
            _id: Types.ObjectId;
            orderId: Types.ObjectId;
            ticketNumber: string;
            type: string;
            status: string;
            orderItemIndex?: number;
            createdAt: Date;
          }>
        >(),
      IssueModel.countDocuments(filter),
    ]);

    const orderIds = issues.map(issue => issue.orderId);
    const orders = await OrderModel.find({ _id: { $in: orderIds } })
      .select({ trackingId: 1, customer: 1, items: 1, createdAt: 1 })
      .populate('customer', 'fullName')
      .lean<
        Array<{
          _id: Types.ObjectId;
          trackingId: string;
          items: Array<{ productSnapshot: { name: string } }>;
          createdAt: Date;
          customer: { _id: Types.ObjectId; fullName: string };
        }>
      >();

    const orderMap = new Map(
      orders.map(order => [order._id.toString(), order])
    );

    return {
      issues: issues.map(issue => {
        const order = orderMap.get(issue.orderId.toString());
        return {
          id: issue._id.toString(),
          ticketNumber: issue.ticketNumber,
          type: issue.type,
          status: issue.status,
          orderId: issue.orderId.toString(),
          trackingId: order?.trackingId || '',
          productName:
            issue.orderItemIndex === undefined
              ? undefined
              : order?.items[issue.orderItemIndex]?.productSnapshot.name,
          orderCreatedAt: (order?.createdAt ?? issue.createdAt).toISOString(),
          customer: {
            id: order?.customer?._id?.toString() || '',
            fullName: order?.customer?.fullName || 'Unknown',
          },
          createdAt: issue.createdAt.toISOString(),
        };
      }),
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async getAdminCustomer(
    params: AdminCustomerParamsRequest
  ): Promise<AdminCustomerResponse> {
    const customer = await UserModel.findOne({
      _id: new Types.ObjectId(params.customerId),
      role: UserRoles.CUSTOMER,
    }).lean<{
      _id: Types.ObjectId;
      fullName: string;
      email: string;
      phoneNumber: string;
      gender: string;
      dob: Date;
      avatarUrl?: string;
      createdAt: Date;
      updatedAt: Date;
    } | null>();

    if (!customer) {
      throw new ApiError('Customer not found', 404);
    }

    const [totalOrders, totalSpentAgg] = await Promise.all([
      OrderModel.countDocuments({ customer: customer._id }),
      OrderModel.aggregate<{ totalSpent: number }>([
        { $match: { customer: customer._id } },
        { $group: { _id: null, totalSpent: { $sum: '$total' } } },
      ]),
    ]);

    const totalSpent = totalSpentAgg[0]?.totalSpent || 0;

    return {
      id: customer._id.toString(),
      fullName: customer.fullName,
      email: customer.email,
      phoneNumber: customer.phoneNumber,
      gender: customer.gender,
      dob: customer.dob,
      avatarUrl: customer.avatarUrl,
      totalOrders,
      totalSpent,
      createdAt: customer.createdAt,
      updatedAt: customer.updatedAt,
    };
  }

  async getAdminCustomerStats(
    params: AdminCustomerParamsRequest
  ): Promise<AdminCustomerStatsResponse> {
    const customerId = new Types.ObjectId(params.customerId);
    const orders = await OrderModel.find({ customer: customerId }).lean<
      Array<{ _id: Types.ObjectId; status: string; total: number }>
    >();
    const orderIds = orders.map(order => order._id);
    const issuesCount = orderIds.length
      ? await IssueModel.countDocuments({ orderId: { $in: orderIds } })
      : 0;

    const ordersByStatus: Record<string, number> = {};
    const totalOrders = orders.length;
    const totalValue = orders.reduce(
      (sum, order) => sum + (order.total || 0),
      0
    );
    for (const order of orders) {
      ordersByStatus[order.status] = (ordersByStatus[order.status] || 0) + 1;
    }

    return {
      ordersByStatus,
      avgOrderValue: totalOrders
        ? Number((totalValue / totalOrders).toFixed(2))
        : 0,
      totalReturns: issuesCount,
    };
  }

  async getAdminCustomerOrders(
    params: AdminCustomerParamsRequest,
    page = 1,
    limit = 10,
    status?: string,
    search?: string
  ): Promise<AdminCustomerOrderListResponse> {
    const skip = (page - 1) * limit;
    const filter: Record<string, unknown> = {
      customer: new Types.ObjectId(params.customerId),
    };
    if (status) filter.status = status;

    if (search) {
      const regex = new RegExp(search, 'i');
      filter.trackingId = regex;
    }

    const [orders, total] = await Promise.all([
      OrderModel.find(filter)
        .populate('brand', 'name')
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit)
        .lean<
          Array<{
            _id: Types.ObjectId;
            trackingId: string;
            status: string;
            total: number;
            createdAt: Date;
            brand: {
              _id: Types.ObjectId;
              name?: { en?: { name?: string }; ar?: { name?: string } };
            };
            items: Array<{ quantity: number }>;
          }>
        >(),
      OrderModel.countDocuments(filter),
    ]);

    return {
      orders: orders.map(order => ({
        id: order._id.toString(),
        trackingId: order.trackingId,
        status: order.status as any,
        total: order.total,
        brand: {
          id: order.brand?._id?.toString() || '',
          name:
            order.brand?.name?.en?.name ||
            order.brand?.name?.ar?.name ||
            'Unknown brand',
        },
        itemCount: order.items.reduce((sum, item) => sum + item.quantity, 0),
        createdAt: order.createdAt.toISOString(),
      })),
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async getAdminCustomerActivity(
    params: AdminCustomerParamsRequest
  ): Promise<AdminCustomerActivityResponse> {
    const customerId = new Types.ObjectId(params.customerId);

    const [orders, reviews] = await Promise.all([
      OrderModel.find({ customer: customerId })
        .select({ trackingId: 1, createdAt: 1 })
        .lean<Array<{ trackingId: string; createdAt: Date }>>(),
      ProductReviewModel.find({ user: customerId })
        .populate('product', 'name')
        .lean<
          Array<{
            rating: number;
            createdAt: Date;
            product: {
              name: { en?: { name?: string }; ar?: { name?: string } };
            };
          }>
        >(),
    ]);

    const activities = [
      ...orders.map(order => ({
        type: 'order_placed' as const,
        description: `Placed order ${order.trackingId}`,
        timestamp: order.createdAt.toISOString(),
      })),
      ...reviews.map(review => ({
        type: 'review_added' as const,
        description: `Reviewed ${review.product?.name?.en?.name || review.product?.name?.ar?.name || 'product'} (${review.rating}★)`,
        timestamp: review.createdAt.toISOString(),
      })),
    ];

    activities.sort((a, b) => (a.timestamp > b.timestamp ? -1 : 1));

    return { activities };
  }

  async updateAdminCustomer(
    params: AdminCustomerParamsRequest,
    data: UpdateAdminCustomerRequest,
    actorId: string
  ): Promise<AdminCustomerResponse> {
    const updatedCustomer = await UserModel.findOneAndUpdate(
      { _id: new Types.ObjectId(params.customerId), role: UserRoles.CUSTOMER },
      { ...data, updatedAt: new Date() },
      { new: true, runValidators: true }
    ).lean<{
      _id: Types.ObjectId;
      fullName: string;
      email: string;
      phoneNumber: string;
      gender: string;
      dob: Date;
      avatarUrl?: string;
      createdAt: Date;
      updatedAt: Date;
    } | null>();

    if (!updatedCustomer) {
      throw new ApiError('Customer not found', 404);
    }

    await UserAuditModel.create({
      user: updatedCustomer._id,
      actor: new Types.ObjectId(actorId),
      action: UserAuditActions.PROFILE_UPDATED,
      details: { fields: Object.keys(data) },
    });

    const [totalOrders, totalSpentAgg] = await Promise.all([
      OrderModel.countDocuments({ customer: updatedCustomer._id }),
      OrderModel.aggregate<{ totalSpent: number }>([
        { $match: { customer: updatedCustomer._id } },
        { $group: { _id: null, totalSpent: { $sum: '$total' } } },
      ]),
    ]);

    return {
      id: updatedCustomer._id.toString(),
      fullName: updatedCustomer.fullName,
      email: updatedCustomer.email,
      phoneNumber: updatedCustomer.phoneNumber,
      gender: updatedCustomer.gender,
      dob: updatedCustomer.dob,
      avatarUrl: updatedCustomer.avatarUrl,
      totalOrders,
      totalSpent: totalSpentAgg[0]?.totalSpent || 0,
      createdAt: updatedCustomer.createdAt,
      updatedAt: updatedCustomer.updatedAt,
    };
  }

  async deleteAdminCustomer(
    params: AdminCustomerParamsRequest
  ): Promise<boolean> {
    const result = await UserModel.findOneAndDelete({
      _id: new Types.ObjectId(params.customerId),
      role: UserRoles.CUSTOMER,
    });
    return !!result;
  }

  // Detail lookup for the admin users edit screen. Role-agnostic (any user id),
  // but super_admin is out of scope and blocked so it can't be opened/edited.
  async getAdminUser(
    params: AdminUserIdParamsRequest
  ): Promise<AdminUserDetailResponse> {
    const user = await UserModel.findById(
      new Types.ObjectId(params.userId)
    ).lean<{
      _id: Types.ObjectId;
      fullName: string;
      email: string;
      role: string;
      isSuspended?: boolean;
      accountStatus?: 'pending' | 'active' | 'rejected';
      suspendedAt?: Date;
      suspensionReason?: string;
      phoneNumber?: string;
      gender?: string;
      dob?: Date;
      createdAt: Date;
      updatedAt: Date;
    } | null>();

    if (!user) {
      throw new ApiError('User not found', 404);
    }
    if (user.role === UserRoles.SUPER_ADMIN) {
      throw new ApiError('Cannot manage super_admin users', 403);
    }

    return {
      id: user._id.toString(),
      fullName: user.fullName,
      email: user.email,
      role: user.role,
      isSuspended: user.isSuspended ?? false,
      accountStatus: user.accountStatus ?? 'active',
      suspendedAt: user.suspendedAt,
      suspensionReason: user.suspensionReason,
      phoneNumber: user.phoneNumber,
      gender: user.gender,
      dob: user.dob,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    };
  }

  // Update a user from the admin users list. Unlike updateAdminCustomer this is
  // NOT role-filtered, so it can edit admins. Uses .save() (not
  // findOneAndUpdate) so the entity pre-save hook hashes a reset password
  // (hook is guarded by isModified('password'), so non-password saves never
  // re-hash). super_admin is never a valid target or destination role.
  async updateAdminUser(
    params: AdminUserIdParamsRequest,
    data: UpdateAdminUserRequest,
    actorId: string
  ): Promise<AdminUserDetailResponse> {
    if (data.role === UserRoles.SUPER_ADMIN) {
      throw new ApiError('Cannot assign the super_admin role', 403);
    }

    const user = await UserModel.findById(new Types.ObjectId(params.userId));
    if (!user) {
      throw new ApiError('User not found', 404);
    }
    if (user.role === UserRoles.SUPER_ADMIN) {
      throw new ApiError('Cannot edit super_admin users', 403);
    }

    if (
      user.role === UserRoles.BRAND_OWNER &&
      data.role !== undefined &&
      data.role !== UserRoles.BRAND_OWNER
    ) {
      throw new ApiError(
        'Vendor roles cannot be changed because the account owns a brand',
        422
      );
    }
    if (data.role === UserRoles.BRAND_OWNER) {
      throw new ApiError('Create vendors through the vendor workflow', 422);
    }
    if (
      user.id === actorId &&
      user.role === UserRoles.ADMIN &&
      data.role !== undefined &&
      data.role !== UserRoles.ADMIN
    ) {
      throw new ApiError('You cannot remove your own admin role', 422);
    }
    if (
      user.role === UserRoles.ADMIN &&
      data.role !== undefined &&
      data.role !== UserRoles.ADMIN
    ) {
      const activeAdmins = await UserModel.countDocuments({
        role: UserRoles.ADMIN,
        isSuspended: { $ne: true },
      });
      if (activeAdmins <= 1) {
        throw new ApiError('At least one active admin is required', 422);
      }
    }

    if (data.email && data.email !== user.email) {
      const existing = await UserModel.findOne({ email: data.email });
      if (existing && existing.id !== user.id) {
        throw new ApiError('User with this email already exists', 409);
      }
    }

    const previousRole = user.role;
    const changedFields: string[] = [];
    if (data.fullName !== undefined && data.fullName !== user.fullName) {
      user.fullName = data.fullName;
      changedFields.push('fullName');
    }
    if (data.email !== undefined && data.email !== user.email) {
      user.email = data.email;
      changedFields.push('email');
    }
    if (data.role !== undefined) user.role = data.role;
    if (data.password) {
      user.password = data.password;
      changedFields.push('password');
    }

    await user.save();

    const audits = [];
    if (data.role !== undefined && data.role !== previousRole) {
      audits.push({
        user: user._id,
        actor: new Types.ObjectId(actorId),
        action: UserAuditActions.ROLE_CHANGED,
        details: { from: previousRole, to: data.role },
      });
    }
    if (changedFields.length > 0) {
      audits.push({
        user: user._id,
        actor: new Types.ObjectId(actorId),
        action: data.password
          ? UserAuditActions.PASSWORD_RESET
          : UserAuditActions.PROFILE_UPDATED,
        details: { fields: changedFields },
      });
    }
    if (audits.length > 0) await UserAuditModel.insertMany(audits);

    return {
      id: user.id,
      fullName: user.fullName,
      email: user.email,
      role: user.role,
      isSuspended: user.isSuspended ?? false,
      accountStatus: user.accountStatus ?? 'active',
      suspendedAt: user.suspendedAt,
      suspensionReason: user.suspensionReason,
      phoneNumber: user.phoneNumber,
      gender: user.gender,
      dob: user.dob,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    };
  }

  async setAdminUserSuspension(
    params: AdminUserIdParamsRequest,
    input: AdminUserSuspensionRequest,
    actorId: string
  ): Promise<AdminUserDetailResponse> {
    if (params.userId === actorId) {
      throw new ApiError('You cannot suspend your own account', 422);
    }
    const user = await UserModel.findById(params.userId);
    if (!user) throw new ApiError('User not found', 404);
    if (
      !new Set<string>([
        UserRoles.CUSTOMER,
        UserRoles.BRAND_OWNER,
        UserRoles.ADMIN,
      ]).has(user.role)
    ) {
      throw new ApiError('This account role is not manageable', 403);
    }
    if (input.suspended && user.role === UserRoles.ADMIN) {
      const activeAdmins = await UserModel.countDocuments({
        role: UserRoles.ADMIN,
        isSuspended: { $ne: true },
      });
      if (activeAdmins <= 1) {
        throw new ApiError('At least one active admin is required', 422);
      }
    }

    user.isSuspended = input.suspended;
    user.suspendedAt = input.suspended ? new Date() : undefined;
    user.suspendedBy = input.suspended
      ? new Types.ObjectId(actorId)
      : undefined;
    user.suspensionReason = input.suspended ? input.reason : undefined;
    await user.save();

    await UserAuditModel.create({
      user: user._id,
      actor: new Types.ObjectId(actorId),
      action: input.suspended
        ? UserAuditActions.SUSPENDED
        : UserAuditActions.REACTIVATED,
      details: input.reason ? { reason: input.reason } : undefined,
    });

    return this.getAdminUser(params);
  }

  async getAdminUserAudit(
    params: AdminUserIdParamsRequest
  ): Promise<AdminUserAuditResponse> {
    const user = await UserModel.findById(params.userId).select({ role: 1 });
    if (!user) throw new ApiError('User not found', 404);
    if (user.role === UserRoles.SUPER_ADMIN) {
      throw new ApiError('Cannot manage super_admin users', 403);
    }
    const rows = await UserAuditModel.find({ user: user._id })
      .populate('actor', 'fullName')
      .sort({ createdAt: -1 })
      .limit(100)
      .lean();
    return rows.map(row => {
      const actor = row.actor as unknown as {
        _id?: Types.ObjectId;
        fullName?: string;
      };
      return {
        id: row._id.toString(),
        action: row.action,
        actorId: actor?._id?.toString() ?? row.actor?.toString() ?? 'unknown',
        actorName: actor?.fullName ?? 'Admin',
        details: row.details,
        createdAt: row.createdAt,
      };
    });
  }

  async getBrandOwnerStats(
    brandOwnerId: string
  ): Promise<AdminBrandOwnerStatsResponse> {
    const brand = await BrandModel.findOne({
      owner: new Types.ObjectId(brandOwnerId),
    })
      .select({ _id: 1 })
      .lean<{ _id: Types.ObjectId } | null>();

    // A brand-owner user can exist before the starter brand is created (or
    // after a brand is removed).  Admin analytics should show an empty state,
    // not turn the whole user-detail screen into an error.
    if (!brand) {
      return {
        totalOrders: 0,
        totalRevenue: 0,
        totalProducts: 0,
        avgRating: 0,
        returnCount: 0,
      };
    }

    const [orders, productIds, productsCount, orderIds] = await Promise.all([
      OrderModel.find({ brand: brand._id }).lean<
        Array<{
          total: number;
          status: string;
          items: Array<{ quantity: number }>;
        }>
      >(),
      ProductModel.find({ brand: brand._id }).distinct('_id'),
      ProductModel.countDocuments({ brand: brand._id }),
      OrderModel.find({ brand: brand._id }).distinct('_id'),
    ]);

    const [ratingAgg, issueCount] = await Promise.all([
      productIds.length
        ? ProductReviewModel.aggregate<{ avgRating: number }>([
            { $match: { product: { $in: productIds } } },
            { $group: { _id: null, avgRating: { $avg: '$rating' } } },
          ])
        : Promise.resolve([]),
      orderIds.length
        ? IssueModel.countDocuments({ orderId: { $in: orderIds } })
        : Promise.resolve(0),
    ]);

    const totalRevenue = orders.reduce(
      (sum, order) => sum + (order.total || 0),
      0
    );
    const totalOrders = orders.length;
    const avgRating = Number((ratingAgg[0]?.avgRating || 0).toFixed(1));

    return {
      totalOrders,
      totalRevenue,
      totalProducts: productsCount,
      avgRating,
      returnCount: issueCount,
    };
  }

  async getBrandOwnerRevenue(
    brandOwnerId: string,
    period: string = DashboardPeriod.MONTHLY
  ): Promise<AdminBrandOwnerRevenueResponse> {
    const dashboardPeriod = period as DashboardPeriodType;
    const { startDate, endDate } = getDateRangeForPeriod(dashboardPeriod);
    const chartKeys = getChartKeysForPeriod(
      dashboardPeriod,
      startDate,
      endDate
    );
    const brand = await BrandModel.findOne({
      owner: new Types.ObjectId(brandOwnerId),
    })
      .select({ _id: 1 })
      .lean<{ _id: Types.ObjectId } | null>();

    if (!brand) {
      return {
        period: dashboardPeriod,
        data: chartKeys.map(date => ({ date, revenue: 0, orderCount: 0 })),
      };
    }
    const chartMap: Record<string, { revenue: number; orderCount: number }> =
      chartKeys.reduce(
        (acc, key) => {
          acc[key] = { revenue: 0, orderCount: 0 };
          return acc;
        },
        {} as Record<string, { revenue: number; orderCount: number }>
      );

    const deliveredOrders = await OrderModel.find({
      brand: brand._id,
      status: OrderStatus.DELIVERED,
      createdAt: { $gte: startDate, $lte: endDate },
    }).lean<Array<{ total: number; createdAt: Date }>>();

    for (const order of deliveredOrders) {
      const key = getBucketKey(order.createdAt, dashboardPeriod);
      if (!chartMap[key]) continue;
      chartMap[key].revenue += order.total || 0;
      chartMap[key].orderCount += 1;
    }

    return {
      period: dashboardPeriod,
      data: chartKeys.map(key => ({
        date: key,
        revenue: chartMap[key]?.revenue || 0,
        orderCount: chartMap[key]?.orderCount || 0,
      })),
    };
  }
}

export const adminService = new AdminService();
