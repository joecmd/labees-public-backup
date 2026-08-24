// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_categories_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandCategoriesResponseModel _$BrandCategoriesResponseModelFromJson(
  Map<String, dynamic> json,
) => BrandCategoriesResponseModel(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : BrandCategoriesDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

BrandCategoriesDataModel _$BrandCategoriesDataModelFromJson(
  Map<String, dynamic> json,
) => BrandCategoriesDataModel(
  brand: json['brand'] == null
      ? null
      : BrandModel.fromJson(json['brand'] as Map<String, dynamic>),
  categories: (json['categories'] as List<dynamic>?)
      ?.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);
