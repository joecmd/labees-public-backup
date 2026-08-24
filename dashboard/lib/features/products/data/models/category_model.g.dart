// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryLocale _$CategoryLocaleFromJson(Map<String, dynamic> json) =>
    CategoryLocale(
      name: json['name'] as String?,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$CategoryLocaleToJson(CategoryLocale instance) =>
    <String, dynamic>{
      'name': instance.name,
      'description': instance.description,
    };

CategoryContent _$CategoryContentFromJson(Map<String, dynamic> json) =>
    CategoryContent(
      en: json['en'] == null
          ? null
          : CategoryLocale.fromJson(json['en'] as Map<String, dynamic>),
      ar: json['ar'] == null
          ? null
          : CategoryLocale.fromJson(json['ar'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CategoryContentToJson(CategoryContent instance) =>
    <String, dynamic>{'en': instance.en, 'ar': instance.ar};

CategoryModel _$CategoryModelFromJson(Map<String, dynamic> json) =>
    CategoryModel(
      id: json['id'] as String,
      slug: json['slug'] as String?,
      content: json['content'] == null
          ? null
          : CategoryContent.fromJson(json['content'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CategoryModelToJson(CategoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'content': instance.content,
    };

CategoriesListData _$CategoriesListDataFromJson(Map<String, dynamic> json) =>
    CategoriesListData(
      categories: (json['categories'] as List<dynamic>)
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: json['pagination'] == null
          ? null
          : PaginationModel.fromJson(
              json['pagination'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$CategoriesListDataToJson(CategoriesListData instance) =>
    <String, dynamic>{
      'categories': instance.categories,
      'pagination': instance.pagination,
    };

CategoriesListApiResponse _$CategoriesListApiResponseFromJson(
  Map<String, dynamic> json,
) => CategoriesListApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : CategoriesListData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CategoriesListApiResponseToJson(
  CategoriesListApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
