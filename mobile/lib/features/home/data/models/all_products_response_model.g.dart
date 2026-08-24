// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'all_products_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AllProductsResponseModel _$AllProductsResponseModelFromJson(
  Map<String, dynamic> json,
) => AllProductsResponseModel(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : AllProductsDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

AllProductsDataModel _$AllProductsDataModelFromJson(
  Map<String, dynamic> json,
) => AllProductsDataModel(
  products: (json['products'] as List<dynamic>?)
      ?.map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: json['pagination'] == null
      ? null
      : PaginationModel.fromJson(json['pagination'] as Map<String, dynamic>),
);
