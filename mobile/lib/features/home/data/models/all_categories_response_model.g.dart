// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'all_categories_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AllCategoriesResponseModel _$AllCategoriesResponseModelFromJson(
  Map<String, dynamic> json,
) => AllCategoriesResponseModel(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : AllCategoriesDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

AllCategoriesDataModel _$AllCategoriesDataModelFromJson(
  Map<String, dynamic> json,
) => AllCategoriesDataModel(
  mainCategories: (json['mainCategories'] as List<dynamic>?)
      ?.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  subCategories: (json['subCategories'] as List<dynamic>?)
      ?.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: json['pagination'] == null
      ? null
      : PaginationModel.fromJson(json['pagination'] as Map<String, dynamic>),
);
