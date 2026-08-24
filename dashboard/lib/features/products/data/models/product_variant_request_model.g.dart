// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_variant_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductVariantBody _$ProductVariantBodyFromJson(Map<String, dynamic> json) =>
    ProductVariantBody(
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

Map<String, dynamic> _$ProductVariantBodyToJson(ProductVariantBody instance) =>
    <String, dynamic>{
      'size': ?instance.size,
      'color': ?instance.color,
      'colorHex': ?instance.colorHex,
      'stock': ?instance.stock,
      'price': ?instance.price,
      'imagePaths': ?instance.imagePaths,
      'sku': ?instance.sku,
    };

CreateVariantRequestModel _$CreateVariantRequestModelFromJson(
  Map<String, dynamic> json,
) => CreateVariantRequestModel(
  productId: json['productId'] as String,
  variant: ProductVariantBody.fromJson(json['variant'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CreateVariantRequestModelToJson(
  CreateVariantRequestModel instance,
) => <String, dynamic>{
  'productId': instance.productId,
  'variant': instance.variant,
};

UpdateVariantRequestModel _$UpdateVariantRequestModelFromJson(
  Map<String, dynamic> json,
) => UpdateVariantRequestModel(
  productId: json['productId'] as String,
  variantIndex: (json['variantIndex'] as num).toInt(),
  variant: ProductVariantBody.fromJson(json['variant'] as Map<String, dynamic>),
);

Map<String, dynamic> _$UpdateVariantRequestModelToJson(
  UpdateVariantRequestModel instance,
) => <String, dynamic>{
  'productId': instance.productId,
  'variantIndex': instance.variantIndex,
  'variant': instance.variant,
};

DeleteVariantRequestModel _$DeleteVariantRequestModelFromJson(
  Map<String, dynamic> json,
) => DeleteVariantRequestModel(
  productId: json['productId'] as String,
  variantIndex: (json['variantIndex'] as num).toInt(),
);

Map<String, dynamic> _$DeleteVariantRequestModelToJson(
  DeleteVariantRequestModel instance,
) => <String, dynamic>{
  'productId': instance.productId,
  'variantIndex': instance.variantIndex,
};
