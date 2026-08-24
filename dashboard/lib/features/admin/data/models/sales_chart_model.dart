import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'sales_chart_model.g.dart';

@JsonSerializable()
class SalesChartPoint {
  final String date;
  final double sales;
  final int orderCount;

  const SalesChartPoint({
    required this.date,
    required this.sales,
    required this.orderCount,
  });

  factory SalesChartPoint.fromJson(Map<String, dynamic> json) =>
      _$SalesChartPointFromJson(json);

  Map<String, dynamic> toJson() => _$SalesChartPointToJson(this);
}

@JsonSerializable()
class SalesChartResponseModel {
  final DashboardPeriod period;
  final List<SalesChartPoint> data;

  const SalesChartResponseModel({required this.period, required this.data});

  factory SalesChartResponseModel.fromJson(Map<String, dynamic> json) =>
      _$SalesChartResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$SalesChartResponseModelToJson(this);
}

@JsonSerializable()
class SalesChartApiResponse {
  final bool? success;
  final SalesChartResponseModel? data;

  const SalesChartApiResponse({this.success, this.data});

  factory SalesChartApiResponse.fromJson(Map<String, dynamic> json) =>
      _$SalesChartApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SalesChartApiResponseToJson(this);
}
