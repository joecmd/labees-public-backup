import 'package:json_annotation/json_annotation.dart';

part 'vendor_stats_model.g.dart';

@JsonSerializable()
class VendorStatsData {
  final String? period;
  final int? totalSales;
  final int? totalOrders;
  final double? totalRevenue;
  // Commission fields: fractional rate (0.15), the platform's cut, and the
  // vendor's payout (revenue - fee). platformFee + payout == totalRevenue.
  final double? commissionRate;
  final double? platformFee;
  final double? payout;
  final double? avgRating;
  final int? returnCount;

  const VendorStatsData({
    this.period,
    this.totalSales,
    this.totalOrders,
    this.totalRevenue,
    this.commissionRate,
    this.platformFee,
    this.payout,
    this.avgRating,
    this.returnCount,
  });

  factory VendorStatsData.fromJson(Map<String, dynamic> json) =>
      _$VendorStatsDataFromJson(json);

  Map<String, dynamic> toJson() => _$VendorStatsDataToJson(this);
}

@JsonSerializable()
class VendorStatsApiResponse {
  final bool? success;
  final VendorStatsData? data;

  const VendorStatsApiResponse({this.success, this.data});

  factory VendorStatsApiResponse.fromJson(Map<String, dynamic> json) =>
      _$VendorStatsApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VendorStatsApiResponseToJson(this);
}
