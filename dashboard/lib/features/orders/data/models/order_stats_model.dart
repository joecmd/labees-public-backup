import 'package:json_annotation/json_annotation.dart';

part 'order_stats_model.g.dart';

@JsonSerializable()
class OrderStatsComparisonModel {
  final double previousPeriodRevenue;
  final double growthPercentage;

  const OrderStatsComparisonModel({
    required this.previousPeriodRevenue,
    required this.growthPercentage,
  });

  factory OrderStatsComparisonModel.fromJson(Map<String, dynamic> json) =>
      _$OrderStatsComparisonModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderStatsComparisonModelToJson(this);
}

@JsonSerializable()
class OrderStatsModel {
  final Map<String, int> ordersByStatus;
  final double averageOrderValue;
  final double totalRevenue;
  final OrderStatsComparisonModel? comparison;

  const OrderStatsModel({
    required this.ordersByStatus,
    required this.averageOrderValue,
    required this.totalRevenue,
    this.comparison,
  });

  int get totalOrders => ordersByStatus.values.fold(0, (a, b) => a + b);
  int get pendingCount => ordersByStatus['pending'] ?? 0;
  int get deliveredCount => ordersByStatus['delivered'] ?? 0;

  factory OrderStatsModel.fromJson(Map<String, dynamic> json) =>
      _$OrderStatsModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderStatsModelToJson(this);
}

@JsonSerializable()
class OrderStatsApiResponse {
  final bool? success;
  final OrderStatsModel? data;

  const OrderStatsApiResponse({this.success, this.data});

  factory OrderStatsApiResponse.fromJson(Map<String, dynamic> json) =>
      _$OrderStatsApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$OrderStatsApiResponseToJson(this);
}
