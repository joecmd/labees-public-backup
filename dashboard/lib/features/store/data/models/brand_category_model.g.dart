// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_category_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandCategoryModel _$BrandCategoryModelFromJson(Map<String, dynamic> json) =>
    BrandCategoryModel(
      id: json['id'] as String,
      slug: json['slug'] as String?,
      content: json['content'] as String?,
      productCount: (json['productCount'] as num?)?.toInt(),
    );

Map<String, dynamic> _$BrandCategoryModelToJson(BrandCategoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'content': instance.content,
      'productCount': instance.productCount,
    };

BrandCategoriesData _$BrandCategoriesDataFromJson(Map<String, dynamic> json) =>
    BrandCategoriesData(
      categories: (json['categories'] as List<dynamic>?)
          ?.map((e) => BrandCategoryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$BrandCategoriesDataToJson(
  BrandCategoriesData instance,
) => <String, dynamic>{'categories': instance.categories};

BrandCategoriesApiResponse _$BrandCategoriesApiResponseFromJson(
  Map<String, dynamic> json,
) => BrandCategoriesApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : BrandCategoriesData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$BrandCategoriesApiResponseToJson(
  BrandCategoriesApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
