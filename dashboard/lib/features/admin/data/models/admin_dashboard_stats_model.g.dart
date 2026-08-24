// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_dashboard_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderStatusCountModel _$OrderStatusCountModelFromJson(
  Map<String, dynamic> json,
) => OrderStatusCountModel(
  status: $enumDecode(
    _$OrderStatusEnumMap,
    json['status'],
    unknownValue: OrderStatus.outForDelivery,
  ),
  count: (json['count'] as num).toInt(),
);

Map<String, dynamic> _$OrderStatusCountModelToJson(
  OrderStatusCountModel instance,
) => <String, dynamic>{
  'status': _$OrderStatusEnumMap[instance.status]!,
  'count': instance.count,
};

const _$OrderStatusEnumMap = {
  OrderStatus.pending: 'pending',
  OrderStatus.preparing: 'preparing',
  OrderStatus.cancellationRequested: 'cancellation_requested',
  OrderStatus.outForDelivery: 'out_for_delivery',
  OrderStatus.delivered: 'delivered',
  OrderStatus.cancelled: 'cancelled',
};

VendorCommissionRowModel _$VendorCommissionRowModelFromJson(
  Map<String, dynamic> json,
) => VendorCommissionRowModel(
  brandId: json['brandId'] as String,
  brandName: json['brandName'] as String,
  commissionRate: (json['commissionRate'] as num).toDouble(),
  orders: (json['orders'] as num).toInt(),
  gross: (json['gross'] as num).toDouble(),
  platformProfit: (json['platformProfit'] as num).toDouble(),
  payoutOwed: (json['payoutOwed'] as num).toDouble(),
);

Map<String, dynamic> _$VendorCommissionRowModelToJson(
  VendorCommissionRowModel instance,
) => <String, dynamic>{
  'brandId': instance.brandId,
  'brandName': instance.brandName,
  'commissionRate': instance.commissionRate,
  'orders': instance.orders,
  'gross': instance.gross,
  'platformProfit': instance.platformProfit,
  'payoutOwed': instance.payoutOwed,
};

AdminDashboardStatsModel _$AdminDashboardStatsModelFromJson(
  Map<String, dynamic> json,
) => AdminDashboardStatsModel(
  period: $enumDecode(_$DashboardPeriodEnumMap, json['period']),
  totalUsers: (json['totalUsers'] as num).toInt(),
  totalOrders: (json['totalOrders'] as num).toInt(),
  totalRevenue: (json['totalRevenue'] as num).toDouble(),
  totalPlatformProfit: (json['totalPlatformProfit'] as num?)?.toDouble() ?? 0,
  totalOwedToVendors: (json['totalOwedToVendors'] as num?)?.toDouble() ?? 0,
  totalShipping: (json['totalShipping'] as num?)?.toDouble() ?? 0,
  activeVendors: (json['activeVendors'] as num).toInt(),
  statusBreakdown: (json['statusBreakdown'] as List<dynamic>)
      .map((e) => OrderStatusCountModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  vendorBreakdown:
      (json['vendorBreakdown'] as List<dynamic>?)
          ?.map(
            (e) => VendorCommissionRowModel.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      [],
);

Map<String, dynamic> _$AdminDashboardStatsModelToJson(
  AdminDashboardStatsModel instance,
) => <String, dynamic>{
  'period': _$DashboardPeriodEnumMap[instance.period]!,
  'totalUsers': instance.totalUsers,
  'totalOrders': instance.totalOrders,
  'totalRevenue': instance.totalRevenue,
  'totalPlatformProfit': instance.totalPlatformProfit,
  'totalOwedToVendors': instance.totalOwedToVendors,
  'totalShipping': instance.totalShipping,
  'activeVendors': instance.activeVendors,
  'statusBreakdown': instance.statusBreakdown,
  'vendorBreakdown': instance.vendorBreakdown,
};

const _$DashboardPeriodEnumMap = {
  DashboardPeriod.daily: 'daily',
  DashboardPeriod.weekly: 'weekly',
  DashboardPeriod.monthly: 'monthly',
  DashboardPeriod.yearly: 'yearly',
};

AdminDashboardStatsApiResponse _$AdminDashboardStatsApiResponseFromJson(
  Map<String, dynamic> json,
) => AdminDashboardStatsApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : AdminDashboardStatsModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AdminDashboardStatsApiResponseToJson(
  AdminDashboardStatsApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
