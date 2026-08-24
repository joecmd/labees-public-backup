// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FavoriteProductModel _$FavoriteProductModelFromJson(
  Map<String, dynamic> json,
) => FavoriteProductModel(
  id: json['id'] as String,
  name: json['name'] as String,
  originalPrice: (json['originalPrice'] as num).toDouble(),
  discount: (json['discount'] as num?)?.toDouble(),
  discountType: json['discountType'] as String?,
  imagePaths: (json['imagePaths'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  brand: FavoriteProductBrandModel.fromJson(
    json['brand'] as Map<String, dynamic>,
  ),
);

FavoriteProductBrandModel _$FavoriteProductBrandModelFromJson(
  Map<String, dynamic> json,
) => FavoriteProductBrandModel(
  id: json['id'] as String,
  name: json['name'] as String,
);
