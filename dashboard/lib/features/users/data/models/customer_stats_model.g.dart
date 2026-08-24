// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerStatsModel _$CustomerStatsModelFromJson(Map<String, dynamic> json) =>
    CustomerStatsModel(
      ordersByStatus: (json['ordersByStatus'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ),
      avgOrderValue: (json['avgOrderValue'] as num).toDouble(),
      totalReturns: (json['totalReturns'] as num).toInt(),
    );

Map<String, dynamic> _$CustomerStatsModelToJson(CustomerStatsModel instance) =>
    <String, dynamic>{
      'ordersByStatus': instance.ordersByStatus,
      'avgOrderValue': instance.avgOrderValue,
      'totalReturns': instance.totalReturns,
    };

CustomerStatsApiResponse _$CustomerStatsApiResponseFromJson(
  Map<String, dynamic> json,
) => CustomerStatsApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : CustomerStatsModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CustomerStatsApiResponseToJson(
  CustomerStatsApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
