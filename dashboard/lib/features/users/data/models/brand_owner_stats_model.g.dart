// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_owner_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandOwnerStatsModel _$BrandOwnerStatsModelFromJson(
  Map<String, dynamic> json,
) => BrandOwnerStatsModel(
  totalOrders: (json['totalOrders'] as num).toInt(),
  totalRevenue: (json['totalRevenue'] as num).toDouble(),
  totalProducts: (json['totalProducts'] as num).toInt(),
  avgRating: (json['avgRating'] as num).toDouble(),
  returnCount: (json['returnCount'] as num).toInt(),
);

Map<String, dynamic> _$BrandOwnerStatsModelToJson(
  BrandOwnerStatsModel instance,
) => <String, dynamic>{
  'totalOrders': instance.totalOrders,
  'totalRevenue': instance.totalRevenue,
  'totalProducts': instance.totalProducts,
  'avgRating': instance.avgRating,
  'returnCount': instance.returnCount,
};

BrandOwnerStatsApiResponse _$BrandOwnerStatsApiResponseFromJson(
  Map<String, dynamic> json,
) => BrandOwnerStatsApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : BrandOwnerStatsModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$BrandOwnerStatsApiResponseToJson(
  BrandOwnerStatsApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
