import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'vendor_revenue_chart_model.g.dart';

@JsonSerializable()
class RevenueChartPoint {
  final String date;
  final double revenue;
  final int orderCount;

  const RevenueChartPoint({
    required this.date,
    required this.revenue,
    required this.orderCount,
  });

  factory RevenueChartPoint.fromJson(Map<String, dynamic> json) =>
      _$RevenueChartPointFromJson(json);

  Map<String, dynamic> toJson() => _$RevenueChartPointToJson(this);
}

@JsonSerializable()
class VendorRevenueChartModel {
  final DashboardPeriod period;
  final List<RevenueChartPoint> data;

  const VendorRevenueChartModel({required this.period, required this.data});

  factory VendorRevenueChartModel.fromJson(Map<String, dynamic> json) =>
      _$VendorRevenueChartModelFromJson(json);

  Map<String, dynamic> toJson() => _$VendorRevenueChartModelToJson(this);
}

@JsonSerializable()
class VendorRevenueChartApiResponse {
  final bool? success;
  final VendorRevenueChartModel? data;

  const VendorRevenueChartApiResponse({this.success, this.data});

  factory VendorRevenueChartApiResponse.fromJson(Map<String, dynamic> json) =>
      _$VendorRevenueChartApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VendorRevenueChartApiResponseToJson(this);
}
