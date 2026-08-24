// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TopSellingProductModel _$TopSellingProductModelFromJson(
  Map<String, dynamic> json,
) => TopSellingProductModel(
  productId: json['productId'] as String?,
  name: json['name'] as String?,
  soldCount: (json['soldCount'] as num?)?.toInt(),
);

Map<String, dynamic> _$TopSellingProductModelToJson(
  TopSellingProductModel instance,
) => <String, dynamic>{
  'productId': instance.productId,
  'name': instance.name,
  'soldCount': instance.soldCount,
};

ProductStatsModel _$ProductStatsModelFromJson(Map<String, dynamic> json) =>
    ProductStatsModel(
      totalProducts: (json['totalProducts'] as num?)?.toInt(),
      lowStockProducts: (json['lowStockProducts'] as num?)?.toInt(),
      outOfStockProducts: (json['outOfStockProducts'] as num?)?.toInt(),
      topSelling: (json['topSelling'] as List<dynamic>?)
          ?.map(
            (e) => TopSellingProductModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      averageRating: (json['averageRating'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$ProductStatsModelToJson(ProductStatsModel instance) =>
    <String, dynamic>{
      'totalProducts': instance.totalProducts,
      'lowStockProducts': instance.lowStockProducts,
      'outOfStockProducts': instance.outOfStockProducts,
      'topSelling': instance.topSelling,
      'averageRating': instance.averageRating,
    };

ProductStatsApiResponse _$ProductStatsApiResponseFromJson(
  Map<String, dynamic> json,
) => ProductStatsApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : ProductStatsModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ProductStatsApiResponseToJson(
  ProductStatsApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
