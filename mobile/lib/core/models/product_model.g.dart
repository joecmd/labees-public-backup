// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductModel _$ProductModelFromJson(Map<String, dynamic> json) => ProductModel(
  id: json['id'] as String?,
  name: json['name'] as String?,
  description: json['description'] as String?,
  originalPrice: (json['originalPrice'] as num?)?.toDouble(),
  price: (json['price'] as num?)?.toDouble(),
  brand: json['brand'] == null
      ? null
      : BrandModel.fromJson(json['brand'] as Map<String, dynamic>),
  category: json['category'] == null
      ? null
      : CategoryModel.fromJson(json['category'] as Map<String, dynamic>),
  imagePaths: (json['imagePaths'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  variants: (json['variants'] as List<dynamic>?)
      ?.map((e) => ProductVariantsModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  discount: json['discount'] as num?,
  discountType: json['discountType'] as String?,
  brandId: json['brandId'] as String?,
  madeToOrder: json['madeToOrder'] as bool?,
  measurementFields: (json['measurementFields'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  sizeGuideUrl: json['sizeGuideUrl'] as String?,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

ProductVariantsModel _$ProductVariantsModelFromJson(
  Map<String, dynamic> json,
) => ProductVariantsModel(
  size: json['size'] as String?,
  color: json['color'] as String?,
  colorHex: json['colorHex'] as String?,
  price: (json['price'] as num?)?.toDouble(),
  stock: (json['stock'] as num?)?.toInt(),
  imagePaths: (json['imagePaths'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
);
