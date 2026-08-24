// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sales_chart_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalesChartDataPoint _$SalesChartDataPointFromJson(Map<String, dynamic> json) =>
    SalesChartDataPoint(
      date: json['date'] as String?,
      sales: (json['sales'] as num?)?.toDouble(),
      orderCount: (json['orderCount'] as num?)?.toInt(),
    );

Map<String, dynamic> _$SalesChartDataPointToJson(
  SalesChartDataPoint instance,
) => <String, dynamic>{
  'date': instance.date,
  'sales': instance.sales,
  'orderCount': instance.orderCount,
};

SalesChartData _$SalesChartDataFromJson(Map<String, dynamic> json) =>
    SalesChartData(
      period: json['period'] as String?,
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => SalesChartDataPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SalesChartDataToJson(SalesChartData instance) =>
    <String, dynamic>{'period': instance.period, 'data': instance.data};

SalesChartApiResponse _$SalesChartApiResponseFromJson(
  Map<String, dynamic> json,
) => SalesChartApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : SalesChartData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SalesChartApiResponseToJson(
  SalesChartApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
