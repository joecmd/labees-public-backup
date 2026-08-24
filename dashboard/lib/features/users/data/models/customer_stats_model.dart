import 'package:json_annotation/json_annotation.dart';

part 'customer_stats_model.g.dart';

/// Matches GET /admin/customers/:customerId/stats response.
/// API returns: { ordersByStatus: { delivered: N, ... }, avgOrderValue, totalReturns }
@JsonSerializable()
class CustomerStatsModel {
  final Map<String, int>? ordersByStatus;
  final double avgOrderValue;
  final int totalReturns;

  const CustomerStatsModel({
    this.ordersByStatus,
    required this.avgOrderValue,
    required this.totalReturns,
  });

  factory CustomerStatsModel.fromJson(Map<String, dynamic> json) =>
      _$CustomerStatsModelFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerStatsModelToJson(this);
}

@JsonSerializable()
class CustomerStatsApiResponse {
  final bool? success;
  final CustomerStatsModel? data;

  const CustomerStatsApiResponse({this.success, this.data});

  factory CustomerStatsApiResponse.fromJson(Map<String, dynamic> json) =>
      _$CustomerStatsApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerStatsApiResponseToJson(this);
}
