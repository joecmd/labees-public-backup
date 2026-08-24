// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_product_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateProductRequestModel _$UpdateProductRequestModelFromJson(
  Map<String, dynamic> json,
) => UpdateProductRequestModel(
  name: json['name'] == null
      ? null
      : BrandName.fromJson(json['name'] as Map<String, dynamic>),
  description: json['description'] == null
      ? null
      : BrandName.fromJson(json['description'] as Map<String, dynamic>),
  originalPrice: (json['originalPrice'] as num?)?.toDouble(),
  discount: json['discount'] as num?,
  discountType: $enumDecodeNullable(
    _$DiscountTypeEnumMap,
    json['discountType'],
  ),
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
  categoryId: json['categoryId'] as String?,
  images: (json['images'] as List<dynamic>?)?.map((e) => e as String).toList(),
);

Map<String, dynamic> _$UpdateProductRequestModelToJson(
  UpdateProductRequestModel instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'description': ?instance.description,
  'originalPrice': ?instance.originalPrice,
  'discount': ?instance.discount,
  'discountType': ?_$DiscountTypeEnumMap[instance.discountType],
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
  'categoryId': ?instance.categoryId,
  'images': ?instance.images,
};

const _$DiscountTypeEnumMap = {
  DiscountType.percentage: 'percentage',
  DiscountType.fixed: 'fixed',
};
