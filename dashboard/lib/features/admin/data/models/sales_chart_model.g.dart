// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sales_chart_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalesChartPoint _$SalesChartPointFromJson(Map<String, dynamic> json) =>
    SalesChartPoint(
      date: json['date'] as String,
      sales: (json['sales'] as num).toDouble(),
      orderCount: (json['orderCount'] as num).toInt(),
    );

Map<String, dynamic> _$SalesChartPointToJson(SalesChartPoint instance) =>
    <String, dynamic>{
      'date': instance.date,
      'sales': instance.sales,
      'orderCount': instance.orderCount,
    };

SalesChartResponseModel _$SalesChartResponseModelFromJson(
  Map<String, dynamic> json,
) => SalesChartResponseModel(
  period: $enumDecode(_$DashboardPeriodEnumMap, json['period']),
  data: (json['data'] as List<dynamic>)
      .map((e) => SalesChartPoint.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$SalesChartResponseModelToJson(
  SalesChartResponseModel instance,
) => <String, dynamic>{
  'period': _$DashboardPeriodEnumMap[instance.period]!,
  'data': instance.data,
};

const _$DashboardPeriodEnumMap = {
  DashboardPeriod.daily: 'daily',
  DashboardPeriod.weekly: 'weekly',
  DashboardPeriod.monthly: 'monthly',
  DashboardPeriod.yearly: 'yearly',
};

SalesChartApiResponse _$SalesChartApiResponseFromJson(
  Map<String, dynamic> json,
) => SalesChartApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : SalesChartResponseModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SalesChartApiResponseToJson(
  SalesChartApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
