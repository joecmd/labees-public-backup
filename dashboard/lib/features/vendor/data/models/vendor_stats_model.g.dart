// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VendorStatsData _$VendorStatsDataFromJson(Map<String, dynamic> json) =>
    VendorStatsData(
      period: json['period'] as String?,
      totalSales: (json['totalSales'] as num?)?.toInt(),
      totalOrders: (json['totalOrders'] as num?)?.toInt(),
      totalRevenue: (json['totalRevenue'] as num?)?.toDouble(),
      commissionRate: (json['commissionRate'] as num?)?.toDouble(),
      platformFee: (json['platformFee'] as num?)?.toDouble(),
      payout: (json['payout'] as num?)?.toDouble(),
      avgRating: (json['avgRating'] as num?)?.toDouble(),
      returnCount: (json['returnCount'] as num?)?.toInt(),
    );

Map<String, dynamic> _$VendorStatsDataToJson(VendorStatsData instance) =>
    <String, dynamic>{
      'period': instance.period,
      'totalSales': instance.totalSales,
      'totalOrders': instance.totalOrders,
      'totalRevenue': instance.totalRevenue,
      'commissionRate': instance.commissionRate,
      'platformFee': instance.platformFee,
      'payout': instance.payout,
      'avgRating': instance.avgRating,
      'returnCount': instance.returnCount,
    };

VendorStatsApiResponse _$VendorStatsApiResponseFromJson(
  Map<String, dynamic> json,
) => VendorStatsApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : VendorStatsData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$VendorStatsApiResponseToJson(
  VendorStatsApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
