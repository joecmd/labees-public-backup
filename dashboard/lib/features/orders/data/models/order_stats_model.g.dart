// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderStatsComparisonModel _$OrderStatsComparisonModelFromJson(
  Map<String, dynamic> json,
) => OrderStatsComparisonModel(
  previousPeriodRevenue: (json['previousPeriodRevenue'] as num).toDouble(),
  growthPercentage: (json['growthPercentage'] as num).toDouble(),
);

Map<String, dynamic> _$OrderStatsComparisonModelToJson(
  OrderStatsComparisonModel instance,
) => <String, dynamic>{
  'previousPeriodRevenue': instance.previousPeriodRevenue,
  'growthPercentage': instance.growthPercentage,
};

OrderStatsModel _$OrderStatsModelFromJson(Map<String, dynamic> json) =>
    OrderStatsModel(
      ordersByStatus: Map<String, int>.from(json['ordersByStatus'] as Map),
      averageOrderValue: (json['averageOrderValue'] as num).toDouble(),
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
      comparison: json['comparison'] == null
          ? null
          : OrderStatsComparisonModel.fromJson(
              json['comparison'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$OrderStatsModelToJson(OrderStatsModel instance) =>
    <String, dynamic>{
      'ordersByStatus': instance.ordersByStatus,
      'averageOrderValue': instance.averageOrderValue,
      'totalRevenue': instance.totalRevenue,
      'comparison': instance.comparison,
    };

OrderStatsApiResponse _$OrderStatsApiResponseFromJson(
  Map<String, dynamic> json,
) => OrderStatsApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : OrderStatsModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$OrderStatsApiResponseToJson(
  OrderStatsApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
