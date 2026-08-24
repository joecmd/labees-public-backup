// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_variant_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductVariantModel _$ProductVariantModelFromJson(Map<String, dynamic> json) =>
    ProductVariantModel(
      id: _readVariantId(json, '_id') as String?,
      size: json['size'] as String?,
      color: json['color'] as String?,
      colorHex: json['colorHex'] as String?,
      stock: (json['stock'] as num?)?.toInt(),
      price: (json['price'] as num?)?.toDouble(),
      imagePaths: (json['imagePaths'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      sku: json['sku'] as String?,
    );

Map<String, dynamic> _$ProductVariantModelToJson(
  ProductVariantModel instance,
) => <String, dynamic>{
  '_id': instance.id,
  'size': instance.size,
  'color': instance.color,
  'colorHex': instance.colorHex,
  'stock': instance.stock,
  'price': instance.price,
  'imagePaths': instance.imagePaths,
  'sku': instance.sku,
};
