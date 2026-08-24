import 'package:json_annotation/json_annotation.dart';

part 'brand_owner_stats_model.g.dart';

/// Matches GET /admin/brand-owners/:brandOwnerId/stats.
/// API returns: { totalOrders, totalRevenue, totalProducts, avgRating, returnCount }
@JsonSerializable()
class BrandOwnerStatsModel {
  final int totalOrders;
  final double totalRevenue;
  final int totalProducts;
  final double avgRating;
  final int returnCount;

  const BrandOwnerStatsModel({
    required this.totalOrders,
    required this.totalRevenue,
    required this.totalProducts,
    required this.avgRating,
    required this.returnCount,
  });

  factory BrandOwnerStatsModel.fromJson(Map<String, dynamic> json) =>
      _$BrandOwnerStatsModelFromJson(json);

  Map<String, dynamic> toJson() => _$BrandOwnerStatsModelToJson(this);
}

@JsonSerializable()
class BrandOwnerStatsApiResponse {
  final bool? success;
  final BrandOwnerStatsModel? data;

  const BrandOwnerStatsApiResponse({this.success, this.data});

  factory BrandOwnerStatsApiResponse.fromJson(Map<String, dynamic> json) =>
      _$BrandOwnerStatsApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BrandOwnerStatsApiResponseToJson(this);
}
