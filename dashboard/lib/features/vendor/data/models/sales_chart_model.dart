import 'package:json_annotation/json_annotation.dart';

part 'sales_chart_model.g.dart';

@JsonSerializable()
class SalesChartDataPoint {
  final String? date;
  final double? sales;
  final int? orderCount;

  const SalesChartDataPoint({this.date, this.sales, this.orderCount});

  factory SalesChartDataPoint.fromJson(Map<String, dynamic> json) =>
      _$SalesChartDataPointFromJson(json);

  Map<String, dynamic> toJson() => _$SalesChartDataPointToJson(this);
}

@JsonSerializable()
class SalesChartData {
  final String? period;
  final List<SalesChartDataPoint>? data;

  const SalesChartData({this.period, this.data});

  factory SalesChartData.fromJson(Map<String, dynamic> json) =>
      _$SalesChartDataFromJson(json);

  Map<String, dynamic> toJson() => _$SalesChartDataToJson(this);
}

@JsonSerializable()
class SalesChartApiResponse {
  final bool? success;
  final SalesChartData? data;

  const SalesChartApiResponse({this.success, this.data});

  factory SalesChartApiResponse.fromJson(Map<String, dynamic> json) =>
      _$SalesChartApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SalesChartApiResponseToJson(this);
}
