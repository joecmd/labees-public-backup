// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_revenue_chart_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RevenueChartPoint _$RevenueChartPointFromJson(Map<String, dynamic> json) =>
    RevenueChartPoint(
      date: json['date'] as String,
      revenue: (json['revenue'] as num).toDouble(),
      orderCount: (json['orderCount'] as num).toInt(),
    );

Map<String, dynamic> _$RevenueChartPointToJson(RevenueChartPoint instance) =>
    <String, dynamic>{
      'date': instance.date,
      'revenue': instance.revenue,
      'orderCount': instance.orderCount,
    };

VendorRevenueChartModel _$VendorRevenueChartModelFromJson(
  Map<String, dynamic> json,
) => VendorRevenueChartModel(
  period: $enumDecode(_$DashboardPeriodEnumMap, json['period']),
  data: (json['data'] as List<dynamic>)
      .map((e) => RevenueChartPoint.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$VendorRevenueChartModelToJson(
  VendorRevenueChartModel instance,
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

VendorRevenueChartApiResponse _$VendorRevenueChartApiResponseFromJson(
  Map<String, dynamic> json,
) => VendorRevenueChartApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : VendorRevenueChartModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$VendorRevenueChartApiResponseToJson(
  VendorRevenueChartApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
