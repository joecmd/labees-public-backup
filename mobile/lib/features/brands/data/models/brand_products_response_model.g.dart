// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_products_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandProductsResponseModel _$BrandProductsResponseModelFromJson(
  Map<String, dynamic> json,
) => BrandProductsResponseModel(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : BrandProductsDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

BrandProductsDataModel _$BrandProductsDataModelFromJson(
  Map<String, dynamic> json,
) => BrandProductsDataModel(
  products: (json['products'] as List<dynamic>?)
      ?.map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: json['pagination'] == null
      ? null
      : PaginationModel.fromJson(json['pagination'] as Map<String, dynamic>),
);
