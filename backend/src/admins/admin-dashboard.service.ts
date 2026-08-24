import {
  BrandModel,
  IssueModel,
  NotificationModel,
  OrderModel,
  ProductModel,
  ProductReviewModel,
  SystemSettingsModel,
  UserModel,
} from '@/entities';
import {
  DashboardPeriod,
  DashboardPeriodType,
} from '@/shared/constants/dashboard';
import { NotificationCtaTargetType, NotificationSectionType } from '@/entities';
import { OrderStatus, OrderStatusType } from '@/shared/constants/orders';
import { UserRoles } from '@/shared/constants/user';
import ApiError from '@/shared/errors/api-error';
import {
  createEmptyChartMap,
  getBucketKey,
  getChartKeysForPeriod,
  getDateRangeForPeriod,
  resolveMonthRange,
  initializeStatusBreakdown,
  mapOrderStatusToDashboardStatus,
} from '@/shared/utils';
import { Types } from 'mongoose';
import {
  AdminDashboardSalesChartResponse,
  AdminDashboardStatsResponse,
  AdminOrderDetailsResponse,
  AdminOrderListQueryRequest,
  AdminOrderListResponse,
  AdminSettingsResponse,
  AdminUpdateOrderStatusResponse,
  UpdateAdminSettingsRequest,
} from './admin.models';

type PopulatedOrder = {
  _id: Types.ObjectId;
  trackingId: string;
  status: OrderStatusType;
  subtotal: number;
  shippingCost: number;
  freeShippingCouponCode?: string;
  estimatedDeliveryDate?: Date;
  adminNotes?: Array<{
    text: string;
    admin: { _id: Types.ObjectId; fullName: string } | Types.ObjectId;
    createdAt: Date;
  }>;
  total: number;
  createdAt: Date;
  updatedAt: Date;
  statusHistory?: Array<{ status: OrderStatusType; timestamp: Date }>;
  brand: {
    _id: Types.ObjectId;
    name?: { en?: { name?: string }; ar?: { name?: string } };
  };
  customer: {
    _id: Types.ObjectId;
    fullName: string;
    email: string;
    phoneNumber: string;
  };
  items: Array<{
    product: Types.ObjectId;
    quantity: number;
    priceAtPurchase: number;
    productSnapshot: {
      name: string;
      imagePath: string;
      variantDetails?: {
        size?: string;
        color?: string;
        colorHex?: string;
      };
    };
  }>;
  shippingAddress: {
    fullName: string;
    street: string;
    city: string;
    postalCode: string;
    country: string;
    phone: string;
  };
};

type LeanSettings = {
  shippingFee: number;
  supportPhone: string;
  supportEmail: string;
  paymentMethods?: Array<{ type: string; enabled: boolean }>;
  notifications?: AdminSettingsResponse['notifications'];
  updatedAt: Date;
};

type VendorAggregatedOrder = {
  _id: Types.ObjectId;
  subtotal: number;
  total: number;
  shippingCost: number;
  createdAt: Date;
  // Present on every order returned by getRevenueOrdersInRange (which filters
  // status === delivered). Sales charts bucket by this delivery time.
  deliveredAt?: Date;
  // Commission snapshot, set when the order reached delivered.
  commissionAmount?: number;
  vendorPayout?: number;
  status: OrderStatusType;
  brand: Types.ObjectId;
  items: Array<{ quantity: number }>;
};

class AdminDashboardService {
  private getBrandName(brand: PopulatedOrder['brand']): string {
    return brand.name?.en?.name || brand.name?.ar?.name || 'Unknown brand';
  }

  /**
   * Orders that count toward revenue/sales analytics.
   *
   * Revenue is recognised on COMPLETION: only orders that have reached
   * `delivered` count, and they count in the period they were DELIVERED
   * (`deliveredAt`), not when they were placed. An order placed in one period
   * but delivered in the next belongs to the delivery period; a placed-but-
   * undelivered order contributes nothing until it completes.
   *
   * Revenue itself uses each order's `subtotal` (item/product price only) —
   * shipping is a pass-through, not vendor earnings — see the reduce() callers.
   */
  private async getRevenueOrdersInRange(
    startDate: Date,
    endDate: Date,
    brandId?: string
  ) {
    const filter: Record<string, unknown> = {
      status: OrderStatus.DELIVERED,
      deliveredAt: { $gte: startDate, $lte: endDate },
    };

    if (brandId) {
      filter.brand = new Types.ObjectId(brandId);
    }

    return OrderModel.find(filter).lean<VendorAggregatedOrder[]>();
  }

  private toSettingsResponse(settings: LeanSettings): AdminSettingsResponse {
    return {
      shippingFee: settings.shippingFee,
      supportPhone: settings.supportPhone,
      supportEmail: settings.supportEmail,
      paymentMethods: settings.paymentMethods,
      notifications: settings.notifications,
      updatedAt: settings.updatedAt.toISOString(),
    };
  }

  private async getOrCreateSettings(): Promise<LeanSettings> {
    const settings = await SystemSettingsModel.findOneAndUpdate(
      { key: 'platform' },
      {
        $setOnInsert: {
          key: 'platform',
          shippingFee: 0,
          supportPhone: '',
          supportEmail: '',
          paymentMethods: [],
          notifications: {},
        },
      },
      {
        new: true,
        upsert: true,
      }
    ).lean<LeanSettings | null>();

    if (!settings) {
      throw new ApiError('Failed to load system settings', 500);
    }

    return settings;
  }

  private async ensureAdminCanUpdateSettings(adminId: string) {
    const admin = await UserModel.findById(adminId)
      .select({ role: 1 })
      .lean<{ role: string } | null>();

    if (!admin) {
      throw new ApiError('Admin user not found', 404);
    }

    if (
      admin.role !== UserRoles.ADMIN &&
      admin.role !== UserRoles.SUPER_ADMIN
    ) {
      throw new ApiError('Only admins can update settings', 403);
    }
  }

  async getAdminDashboardStats(
    period: DashboardPeriodType = DashboardPeriod.MONTHLY,
    month?: string
  ): Promise<AdminDashboardStatsResponse> {
    // Stat cards are scoped to a SINGLE month (Shopify-style): the picked
    // `month` (YYYY-MM) or the current month by default — so on the 1st the
    // numbers reset to zero and climb. The sales chart is unaffected (12mo).
    const { range, month: activeMonth } = resolveMonthRange(month);
    const { startDate, endDate } = range;

    const [totalUsers, allOrders, revenueOrders, activeWindowOrders] =
      await Promise.all([
        UserModel.countDocuments({
          role: {
            $in: [UserRoles.CUSTOMER, UserRoles.BRAND_OWNER, UserRoles.ADMIN],
          },
        }),
        OrderModel.find({}).lean<Array<{ status: OrderStatusType }>>(),
        this.getRevenueOrdersInRange(startDate, endDate),
        OrderModel.find({
          createdAt: { $gte: startDate, $lte: endDate },
        })
          .select({ brand: 1 })
          .lean<Array<{ brand: Types.ObjectId }>>(),
      ]);

    // Orders placed in the selected month (excluding cancelled) — month-scoped
    // so the card resets with the rest each month.
    const totalOrders = await OrderModel.countDocuments({
      status: { $ne: OrderStatus.CANCELLED },
      createdAt: { $gte: startDate, $lte: endDate },
    });

    // Revenue = subtotal (item price) only; shipping is a pass-through.
    const totalRevenue = revenueOrders.reduce(
      (sum, order) => sum + (order.subtotal || 0),
      0
    );
    // Platform's cut = Σ commission; what we owe vendors = Σ payout; shipping is
    // collected separately (platform keeps it, not commissioned).
    const totalPlatformProfit = Number(
      revenueOrders
        .reduce((sum, order) => sum + (order.commissionAmount || 0), 0)
        .toFixed(2)
    );
    const totalOwedToVendors = Number(
      revenueOrders
        .reduce((sum, order) => sum + (order.vendorPayout || 0), 0)
        .toFixed(2)
    );
    const totalShipping = Number(
      revenueOrders
        .reduce((sum, order) => sum + (order.shippingCost || 0), 0)
        .toFixed(2)
    );

    const activeVendorIds = new Set(
      activeWindowOrders.map(order => order.brand.toString())
    );

    const vendorBreakdown = await this.getVendorCommissionBreakdown(
      startDate,
      endDate
    );

    const statusBreakdownMap = initializeStatusBreakdown();
    for (const order of allOrders) {
      const dashboardStatus = mapOrderStatusToDashboardStatus(order.status);
      statusBreakdownMap[dashboardStatus] += 1;
    }

    return {
      period,
      month: activeMonth,
      totalUsers,
      totalOrders,
      totalRevenue,
      totalPlatformProfit,
      totalOwedToVendors,
      totalShipping,
      activeVendors: activeVendorIds.size,
      statusBreakdown: Object.entries(statusBreakdownMap).map(
        ([status, count]) => ({
          status: status as keyof typeof statusBreakdownMap,
          count,
        })
      ),
      vendorBreakdown,
    };
  }

  /**
   * Per-vendor commission breakdown over delivered orders in the range.
   * Groups delivered orders by brand, summing gross (subtotal), platform
   * profit (commissionAmount), and payout owed (vendorPayout), and joins the
   * brand name + its current rate. Powers the admin dashboard vendor table.
   */
  private async getVendorCommissionBreakdown(
    startDate: Date,
    endDate: Date
  ): Promise<
    Array<{
      brandId: string;
      brandName: string;
      commissionRate: number;
      orders: number;
      gross: number;
      platformProfit: number;
      payoutOwed: number;
    }>
  > {
    const rows = await OrderModel.aggregate<{
      _id: Types.ObjectId;
      orders: number;
      gross: number;
      platformProfit: number;
      payoutOwed: number;
      brandName: string;
      commissionRate: number;
    }>([
      {
        $match: {
          status: OrderStatus.DELIVERED,
          deliveredAt: { $gte: startDate, $lte: endDate },
        },
      },
      {
        $group: {
          _id: '$brand',
          orders: { $sum: 1 },
          gross: { $sum: '$subtotal' },
          platformProfit: { $sum: '$commissionAmount' },
          payoutOwed: { $sum: '$vendorPayout' },
        },
      },
      {
        $lookup: {
          from: 'brands',
          localField: '_id',
          foreignField: '_id',
          as: 'brand',
        },
      },
      { $unwind: { path: '$brand', preserveNullAndEmptyArrays: true } },
      {
        $project: {
          orders: 1,
          gross: 1,
          platformProfit: 1,
          payoutOwed: 1,
          brandName: {
            $ifNull: ['$brand.name.en.name', 'Unknown brand'],
          },
          commissionRate: { $ifNull: ['$brand.commissionRate', 0] },
        },
      },
      { $sort: { gross: -1 } },
    ]);

    return rows.map(r => ({
      brandId: r._id.toString(),
      brandName: r.brandName,
      commissionRate: r.commissionRate,
      orders: r.orders,
      gross: Number((r.gross || 0).toFixed(2)),
      platformProfit: Number((r.platformProfit || 0).toFixed(2)),
      payoutOwed: Number((r.payoutOwed || 0).toFixed(2)),
    }));
  }

  async getAdminDashboardSalesChart(
    period: DashboardPeriodType = DashboardPeriod.MONTHLY
  ): Promise<AdminDashboardSalesChartResponse> {
    const { startDate, endDate } = getDateRangeForPeriod(period);
    const chartKeys = getChartKeysForPeriod(period, startDate, endDate);
    const chartMap = createEmptyChartMap(chartKeys);

    const revenueOrders = await this.getRevenueOrdersInRange(
      startDate,
      endDate
    );

    for (const order of revenueOrders) {
      // Revenue is recognised on completion, so bucket by delivery time.
      const key = getBucketKey(order.deliveredAt ?? order.createdAt, period);
      if (!chartMap[key]) continue;

      chartMap[key].sales += order.subtotal || 0;
      chartMap[key].orderCount += 1;
    }

    return {
      period,
      data: chartKeys.map(key => ({
        date: key,
        sales: chartMap[key]?.sales || 0,
        orderCount: chartMap[key]?.orderCount || 0,
      })),
    };
  }

  async getAdminOrders(
    query: AdminOrderListQueryRequest
  ): Promise<AdminOrderListResponse> {
    const page = query.page || 1;
    const limit = query.limit || 10;
    const skip = (page - 1) * limit;

    const filter: Record<string, unknown> = {};
    if (query.status) {
      filter.status = query.status;
    }

    if (query.search) {
      const regex = new RegExp(query.search, 'i');
      const matchedCustomers = await UserModel.find({ fullName: regex })
        .select({ _id: 1 })
        .lean<Array<{ _id: Types.ObjectId }>>();
      const customerIds = matchedCustomers.map(customer => customer._id);

      filter.$or = [
        { trackingId: regex },
        ...(customerIds.length ? [{ customer: { $in: customerIds } }] : []),
      ];
    }

    const sortPayload: Record<string, 1 | -1> = { createdAt: -1 };
    if (query.sort) {
      const [field, direction] = query.sort.split('_');
      sortPayload[field] = direction === 'asc' ? 1 : -1;
    }

    const [orders, total] = await Promise.all([
      OrderModel.find(filter)
        .populate('brand', 'name')
        .populate('customer', 'fullName email phoneNumber')
        .sort(sortPayload)
        .skip(skip)
        .limit(limit)
        .lean<PopulatedOrder[]>(),
      OrderModel.countDocuments(filter),
    ]);

    return {
      orders: orders.map(order => ({
        id: order._id.toString(),
        trackingId: order.trackingId,
        status: order.status,
        total: order.total,
        createdAt: order.createdAt.toISOString(),
        brand: {
          id: order.brand?._id?.toString() || '',
          name: this.getBrandName(order.brand),
        },
        customer: {
          id: order.customer?._id?.toString() || '',
          fullName: order.customer?.fullName || '',
          email: order.customer?.email || '',
          phone: order.customer?.phoneNumber || '',
        },
        itemCount: order.items.reduce((sum, item) => sum + item.quantity, 0),
      })),
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async getAdminOrderById(orderId: string): Promise<AdminOrderDetailsResponse> {
    const order = await OrderModel.findById(orderId)
      .populate('brand', 'name')
      .populate('customer', 'fullName email phoneNumber')
      .populate('adminNotes.admin', 'fullName')
      .lean<PopulatedOrder | null>();

    if (!order) {
      throw new ApiError('Order not found', 404);
    }

    const timeline = (order.statusHistory ?? []).map(entry => ({
      status: entry.status,
      timestamp: entry.timestamp.toISOString(),
    }));

    return {
      id: order._id.toString(),
      trackingId: order.trackingId,
      status: order.status,
      subtotal: order.subtotal,
      shippingCost: order.shippingCost,
      freeShippingCouponCode: order.freeShippingCouponCode,
      total: order.total,
      estimatedDeliveryDate: order.estimatedDeliveryDate?.toISOString(),
      adminNotes: (order.adminNotes ?? []).map(note => {
        const populated = note.admin as {
          _id?: Types.ObjectId;
          fullName?: string;
        } | null;
        return {
          text: note.text,
          adminId:
            populated?._id?.toString() ?? note.admin?.toString() ?? 'unknown',
          adminName: populated?.fullName ?? 'Admin',
          createdAt: note.createdAt.toISOString(),
        };
      }),
      createdAt: order.createdAt.toISOString(),
      updatedAt: order.updatedAt.toISOString(),
      brand: {
        id: order.brand?._id?.toString() || '',
        name: this.getBrandName(order.brand),
      },
      customer: {
        id: order.customer?._id?.toString() || '',
        fullName: order.customer?.fullName || '',
        email: order.customer?.email || '',
        phone: order.customer?.phoneNumber || '',
      },
      shippingAddress: order.shippingAddress,
      items: order.items.map(item => ({
        product: {
          id: item.product.toString(),
          name: item.productSnapshot.name,
          imagePath: item.productSnapshot.imagePath,
        },
        variantDetails: item.productSnapshot.variantDetails,
        quantity: item.quantity,
        priceAtPurchase: item.priceAtPurchase,
        lineTotal: item.quantity * item.priceAtPurchase,
      })),
      timeline,
    };
  }

  async updateAdminOrderStatus(
    adminId: string,
    orderId: string,
    newStatus: OrderStatusType
  ): Promise<AdminUpdateOrderStatusResponse> {
    const admin = await UserModel.findById(adminId)
      .select({ role: 1 })
      .lean<{ role: string } | null>();

    if (!admin) {
      throw new ApiError('Admin user not found', 404);
    }

    if (
      admin.role !== UserRoles.ADMIN &&
      admin.role !== UserRoles.SUPER_ADMIN
    ) {
      throw new ApiError('Insufficient permissions', 403);
    }

    const order = await OrderModel.findById(orderId);
    if (!order) {
      throw new ApiError('Order not found', 404);
    }

    // Admins may move an order to ANY status (owner decision) — including from
    // out_for_delivery and even backwards out of delivered. The Zod schema
    // already guarantees `newStatus` is one of the valid OrderStatus values, so
    // no transition-map gate here. The order pre-save hook keeps accounting
    // honest: it stamps deliveredAt+commission on entering `delivered` and
    // clears them on leaving it.
    const previousStatus = order.status;
    order.status = newStatus;
    await order.save();

    await NotificationModel.create({
      user: order.customer,
      sectionType: NotificationSectionType.SYSTEM_UPDATES,
      title: 'Order status updated',
      body: `Your order ${order.trackingId} status changed to ${newStatus}.`,
      cta: {
        label: 'View order',
        targetType: NotificationCtaTargetType.ORDER,
        targetId: order._id.toString(),
      },
      isRead: false,
    });

    return {
      orderId: order.id,
      previousStatus,
      newStatus: order.status,
    };
  }

  async addAdminOrderNote(adminId: string, orderId: string, text: string) {
    const order = await OrderModel.findByIdAndUpdate(
      orderId,
      {
        $push: {
          adminNotes: {
            text: text.trim(),
            admin: new Types.ObjectId(adminId),
            createdAt: new Date(),
          },
        },
      },
      { new: true, runValidators: true }
    );
    if (!order) throw new ApiError('Order not found', 404);
    return { orderId: order.id };
  }

  async getAdminSettings(): Promise<AdminSettingsResponse> {
    const settings = await this.getOrCreateSettings();
    return this.toSettingsResponse(settings);
  }

  async updateAdminSettings(
    adminId: string,
    payload: UpdateAdminSettingsRequest
  ): Promise<AdminSettingsResponse> {
    await this.ensureAdminCanUpdateSettings(adminId);

    const updatePayload: Record<string, unknown> = {};

    if (payload.shippingFee !== undefined) {
      updatePayload.shippingFee = payload.shippingFee;
    }

    if (payload.supportPhone !== undefined) {
      updatePayload.supportPhone = payload.supportPhone;
    }

    if (payload.supportEmail !== undefined) {
      updatePayload.supportEmail = payload.supportEmail;
    }

    if (payload.paymentMethods !== undefined) {
      updatePayload.paymentMethods = payload.paymentMethods;
    }

    if (payload.notifications !== undefined) {
      updatePayload.notifications = payload.notifications;
    }

    const settings = await SystemSettingsModel.findOneAndUpdate(
      { key: 'platform' },
      {
        $setOnInsert: {
          key: 'platform',
        },
        $set: updatePayload,
      },
      {
        new: true,
        upsert: true,
        setDefaultsOnInsert: true,
      }
    ).lean<LeanSettings | null>();

    if (!settings) {
      throw new ApiError('Failed to update system settings', 500);
    }

    return this.toSettingsResponse(settings);
  }

  async getVendorDashboardStats(
    vendorUserId: string,
    period: DashboardPeriodType = DashboardPeriod.MONTHLY,
    month?: string
  ) {
    const brand = await BrandModel.findOne({
      owner: new Types.ObjectId(vendorUserId),
    })
      .sort({ isShowcase: 1, createdAt: 1 })
      .select({ _id: 1, commissionRate: 1 })
      .lean<{ _id: Types.ObjectId; commissionRate?: number } | null>();

    if (!brand) {
      throw new ApiError('Brand not found for this vendor', 404);
    }

    // Cards scoped to a single month (current by default) — see admin stats.
    const { range, month: activeMonth } = resolveMonthRange(month);
    const { startDate, endDate } = range;

    const [allBrandOrders, revenueBrandOrders, productIds] = await Promise.all([
      OrderModel.find({
        brand: brand._id,
        status: { $ne: OrderStatus.CANCELLED },
        createdAt: { $gte: startDate, $lte: endDate },
      }).lean<VendorAggregatedOrder[]>(),
      this.getRevenueOrdersInRange(startDate, endDate, brand._id.toString()),
      ProductModel.find({ brand: brand._id })
        .select({ _id: 1 })
        .lean<Array<{ _id: Types.ObjectId }>>(),
    ]);

    const totalOrders = allBrandOrders.length;
    // Revenue = subtotal (item price) only; shipping is a pass-through.
    const totalRevenue = revenueBrandOrders.reduce(
      (sum, order) => sum + (order.subtotal || 0),
      0
    );
    const totalSales = revenueBrandOrders.reduce(
      (sum, order) =>
        sum +
        order.items.reduce((itemsSum, item) => itemsSum + item.quantity, 0),
      0
    );
    // Platform fee taken from this vendor, and what they're owed, over the
    // delivered orders in range. platformFee + payout == totalRevenue.
    const platformFee = Number(
      revenueBrandOrders
        .reduce((sum, order) => sum + (order.commissionAmount || 0), 0)
        .toFixed(2)
    );
    const payout = Number(
      revenueBrandOrders
        .reduce((sum, order) => sum + (order.vendorPayout || 0), 0)
        .toFixed(2)
    );

    const productObjectIds = productIds.map(product => product._id);

    const [ratingAgg, issueCount] = await Promise.all([
      productObjectIds.length > 0
        ? ProductReviewModel.aggregate<{ avgRating: number }>([
            {
              $match: {
                product: { $in: productObjectIds },
              },
            },
            {
              $group: {
                _id: null,
                avgRating: { $avg: '$rating' },
              },
            },
          ])
        : Promise.resolve([]),
      OrderModel.find({
        brand: brand._id,
        createdAt: { $gte: startDate, $lte: endDate },
      })
        .select({ _id: 1 })
        .lean<Array<{ _id: Types.ObjectId }>>()
        .then(orders => orders.map(order => order._id))
        .then(orderIds => {
          if (orderIds.length === 0) return 0;
          return IssueModel.countDocuments({
            orderId: { $in: orderIds },
            createdAt: { $gte: startDate, $lte: endDate },
          });
        }),
    ]);

    const avgRating = Number((ratingAgg[0]?.avgRating || 0).toFixed(1));

    return {
      period,
      month: activeMonth,
      totalSales,
      totalOrders,
      totalRevenue,
      commissionRate: brand.commissionRate ?? 0,
      platformFee,
      payout,
      avgRating,
      returnCount: issueCount,
    };
  }

  async getVendorDashboardSalesChart(
    vendorUserId: string,
    period: DashboardPeriodType = DashboardPeriod.MONTHLY
  ) {
    const brand = await BrandModel.findOne({
      owner: new Types.ObjectId(vendorUserId),
    })
      .sort({ isShowcase: 1, createdAt: 1 })
      .select({ _id: 1 })
      .lean<{ _id: Types.ObjectId } | null>();

    if (!brand) {
      throw new ApiError('Brand not found for this vendor', 404);
    }

    const { startDate, endDate } = getDateRangeForPeriod(period);
    const chartKeys = getChartKeysForPeriod(period, startDate, endDate);
    const chartMap = createEmptyChartMap(chartKeys);

    const revenueOrders = await this.getRevenueOrdersInRange(
      startDate,
      endDate,
      brand._id.toString()
    );

    for (const order of revenueOrders) {
      // Revenue is recognised on completion, so bucket by delivery time.
      const key = getBucketKey(order.deliveredAt ?? order.createdAt, period);
      if (!chartMap[key]) continue;

      chartMap[key].sales += order.subtotal || 0;
      chartMap[key].orderCount += 1;
    }

    return {
      period,
      data: chartKeys.map(key => ({
        date: key,
        sales: chartMap[key]?.sales || 0,
        orderCount: chartMap[key]?.orderCount || 0,
      })),
    };
  }

  async getVendorProductsStats(vendorUserId: string) {
    const brand = await BrandModel.findOne({
      owner: new Types.ObjectId(vendorUserId),
    })
      .sort({ isShowcase: 1, createdAt: 1 })
      .select({ _id: 1 })
      .lean<{ _id: Types.ObjectId } | null>();

    if (!brand) {
      throw new ApiError('Brand not found for this vendor', 404);
    }

    const variantless = {
      $or: [{ variants: { $exists: false } }, { variants: { $size: 0 } }],
    };
    const lowStockVariantProduct = {
      $expr: {
        $gt: [
          {
            $size: {
              $filter: {
                input: { $ifNull: ['$variants', []] },
                as: 'variant',
                cond: {
                  $and: [
                    { $gt: [{ $ifNull: ['$$variant.stock', 0] }, 0] },
                    {
                      $lte: [
                        { $ifNull: ['$$variant.stock', 0] },
                        { $ifNull: ['$lowStockThreshold', 5] },
                      ],
                    },
                  ],
                },
              },
            },
          },
          0,
        ],
      },
    };
    const lowStockBaseProduct = {
      $and: [
        variantless,
        { inventoryTracked: true },
        {
          $expr: {
            $and: [
              { $gt: [{ $ifNull: ['$stock', 0] }, 0] },
              {
                $lte: [
                  { $ifNull: ['$stock', 0] },
                  { $ifNull: ['$lowStockThreshold', 5] },
                ],
              },
            ],
          },
        },
      ],
    };

    const [totalProducts, lowStockProducts, outOfStockProducts, productIds] =
      await Promise.all([
        ProductModel.countDocuments({ brand: brand._id }),
        ProductModel.countDocuments({
          brand: brand._id,
          $or: [
            lowStockVariantProduct,
            lowStockBaseProduct,
          ],
        }),
        ProductModel.countDocuments({
          brand: brand._id,
          $or: [
            // A variant product is out of stock only when no variant has a
            // positive quantity. One sold-out size must not hide another
            // stocked size.
            {
              $and: [
                { variants: { $exists: true, $ne: [] } },
                {
                  variants: {
                    $not: { $elemMatch: { stock: { $gt: 0 } } },
                  },
                },
              ],
            },
            {
              $and: [
                variantless,
                { inventoryTracked: true },
                {
                  $or: [
                    { stock: { $lte: 0 } },
                    { stock: { $exists: false } },
                  ],
                },
              ],
            },
          ],
        }),
        ProductModel.find({ brand: brand._id })
          .select({ _id: 1 })
          .lean<Array<{ _id: Types.ObjectId }>>(),
      ]);

    const productObjectIds = productIds.map(p => p._id);

    // Top selling products: count how many times each product appears in order items
    const topSellingAgg = await (productObjectIds.length > 0
      ? OrderModel.aggregate<{
          _id: Types.ObjectId;
          totalSold: number;
          productName: string;
        }>([
          { $unwind: '$items' },
          { $match: { 'items.product': { $in: productObjectIds } } },
          {
            $group: {
              _id: '$items.product',
              totalSold: { $sum: '$items.quantity' },
              productName: { $first: '$items.productSnapshot.name' },
            },
          },
          { $sort: { totalSold: -1 } },
          { $limit: 5 },
        ])
      : Promise.resolve([]));

    const ratingAgg =
      productObjectIds.length > 0
        ? await ProductReviewModel.aggregate<{ avgRating: number }>([
            { $match: { product: { $in: productObjectIds } } },
            { $group: { _id: null, avgRating: { $avg: '$rating' } } },
          ])
        : [];

    return {
      totalProducts,
      lowStockProducts,
      outOfStockProducts,
      topSelling: topSellingAgg.map(p => ({
        productId: p._id.toString(),
        name: p.productName,
        soldCount: p.totalSold,
      })),
      averageRating: Number((ratingAgg[0]?.avgRating || 0).toFixed(1)),
    };
  }
}

export const adminDashboardService = new AdminDashboardService();
