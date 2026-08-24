import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'admin_dashboard_stats_model.g.dart';

@JsonSerializable()
class OrderStatusCountModel {
  @JsonKey(unknownEnumValue: OrderStatus.outForDelivery)
  final OrderStatus status;
  final int count;

  const OrderStatusCountModel({required this.status, required this.count});

  factory OrderStatusCountModel.fromJson(Map<String, dynamic> json) =>
      _$OrderStatusCountModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderStatusCountModelToJson(this);
}

/// One row of the admin per-vendor commission table.
@JsonSerializable()
class VendorCommissionRowModel {
  final String brandId;
  final String brandName;
  final double commissionRate;
  final int orders;
  final double gross;
  final double platformProfit;
  final double payoutOwed;

  const VendorCommissionRowModel({
    required this.brandId,
    required this.brandName,
    required this.commissionRate,
    required this.orders,
    required this.gross,
    required this.platformProfit,
    required this.payoutOwed,
  });

  factory VendorCommissionRowModel.fromJson(Map<String, dynamic> json) =>
      _$VendorCommissionRowModelFromJson(json);

  Map<String, dynamic> toJson() => _$VendorCommissionRowModelToJson(this);
}

@JsonSerializable()
class AdminDashboardStatsModel {
  final DashboardPeriod period;
  final int totalUsers;
  final int totalOrders;
  final double totalRevenue;
  // Commission totals: platform's cut (Σ commission), what we owe vendors
  // (Σ payout), and shipping collected (separate bucket). Default 0 for
  // backward-compatibility with older responses.
  @JsonKey(defaultValue: 0)
  final double totalPlatformProfit;
  @JsonKey(defaultValue: 0)
  final double totalOwedToVendors;
  @JsonKey(defaultValue: 0)
  final double totalShipping;
  final int activeVendors;
  final List<OrderStatusCountModel> statusBreakdown;
  @JsonKey(defaultValue: [])
  final List<VendorCommissionRowModel> vendorBreakdown;

  const AdminDashboardStatsModel({
    required this.period,
    required this.totalUsers,
    required this.totalOrders,
    required this.totalRevenue,
    this.totalPlatformProfit = 0,
    this.totalOwedToVendors = 0,
    this.totalShipping = 0,
    required this.activeVendors,
    required this.statusBreakdown,
    this.vendorBreakdown = const [],
  });

  factory AdminDashboardStatsModel.fromJson(Map<String, dynamic> json) =>
      _$AdminDashboardStatsModelFromJson(json);

  Map<String, dynamic> toJson() => _$AdminDashboardStatsModelToJson(this);
}

@JsonSerializable()
class AdminDashboardStatsApiResponse {
  final bool? success;
  final AdminDashboardStatsModel? data;

  const AdminDashboardStatsApiResponse({this.success, this.data});

  factory AdminDashboardStatsApiResponse.fromJson(Map<String, dynamic> json) =>
      _$AdminDashboardStatsApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AdminDashboardStatsApiResponseToJson(this);
}
