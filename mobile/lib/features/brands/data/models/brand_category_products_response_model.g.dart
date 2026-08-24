// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_category_products_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandCategoryProductsResponseModel _$BrandCategoryProductsResponseModelFromJson(
  Map<String, dynamic> json,
) => BrandCategoryProductsResponseModel(
  success: json['success'] as bool,
  data: json['data'] == null
      ? null
      : BrandCategoryProductsData.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

BrandCategoryProductsData _$BrandCategoryProductsDataFromJson(
  Map<String, dynamic> json,
) => BrandCategoryProductsData(
  products: (json['products'] as List<dynamic>?)
      ?.map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: json['pagination'] == null
      ? null
      : PaginationModel.fromJson(json['pagination'] as Map<String, dynamic>),
);
