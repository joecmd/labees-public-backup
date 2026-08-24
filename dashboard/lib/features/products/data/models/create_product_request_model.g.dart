// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_product_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateProductRequestModel _$CreateProductRequestModelFromJson(
  Map<String, dynamic> json,
) => CreateProductRequestModel(
  name: BrandName.fromJson(json['name'] as Map<String, dynamic>),
  description: json['description'] == null
      ? null
      : BrandName.fromJson(json['description'] as Map<String, dynamic>),
  originalPrice: (json['originalPrice'] as num).toDouble(),
  discount: json['discount'] as num? ?? 0,
  discountType:
      $enumDecodeNullable(_$DiscountTypeEnumMap, json['discountType']) ??
      DiscountType.percentage,
  stock: (json['stock'] as num?)?.toInt(),
  inventoryTracked: json['inventoryTracked'] as bool?,
  lowStockThreshold: (json['lowStockThreshold'] as num?)?.toInt(),
  deliveryTime: json['deliveryTime'] as String?,
  deliveryNotes: json['deliveryNotes'] as String?,
  minOrderQty: (json['minOrderQty'] as num?)?.toInt(),
  maxOrderQty: (json['maxOrderQty'] as num?)?.toInt(),
  madeToOrder: json['madeToOrder'] as bool?,
  measurementFields: (json['measurementFields'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  sizeGuideUrl: json['sizeGuideUrl'] as String?,
  labels: (json['labels'] as List<dynamic>?)?.map((e) => e as String).toList(),
  brandId: json['brandId'] as String,
  categoryId: json['categoryId'] as String,
  images: (json['images'] as List<dynamic>).map((e) => e as String).toList(),
  variants: (json['variants'] as List<dynamic>?)
      ?.map((e) => ProductVariantBody.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$CreateProductRequestModelToJson(
  CreateProductRequestModel instance,
) => <String, dynamic>{
  'name': instance.name,
  'description': ?instance.description,
  'originalPrice': instance.originalPrice,
  'discount': instance.discount,
  'discountType': _$DiscountTypeEnumMap[instance.discountType]!,
  'stock': ?instance.stock,
  'inventoryTracked': ?instance.inventoryTracked,
  'lowStockThreshold': ?instance.lowStockThreshold,
  'deliveryTime': ?instance.deliveryTime,
  'deliveryNotes': ?instance.deliveryNotes,
  'minOrderQty': ?instance.minOrderQty,
  'maxOrderQty': ?instance.maxOrderQty,
  'madeToOrder': ?instance.madeToOrder,
  'measurementFields': ?instance.measurementFields,
  'sizeGuideUrl': ?instance.sizeGuideUrl,
  'labels': ?instance.labels,
  'brandId': instance.brandId,
  'categoryId': instance.categoryId,
  'images': instance.images,
  'variants': ?instance.variants,
};

const _$DiscountTypeEnumMap = {
  DiscountType.percentage: 'percentage',
  DiscountType.fixed: 'fixed',
};
