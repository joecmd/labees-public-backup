// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryModel _$CategoryModelFromJson(Map<String, dynamic> json) =>
    CategoryModel(
      id: json['id'] as String,
      slug: json['slug'] as String,
      content: _contentStringOrNull(json['content']),
      imageUrl: json['imageUrl'] as String?,
      parent: json['parent'] as String?,
      level: (json['level'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool?,
      sortOrder: (json['sortOrder'] as num?)?.toInt(),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$CategoryModelToJson(CategoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'content': instance.content,
      'imageUrl': instance.imageUrl,
      'parent': instance.parent,
      'level': instance.level,
      'isActive': instance.isActive,
      'sortOrder': instance.sortOrder,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

CategoriesListData _$CategoriesListDataFromJson(Map<String, dynamic> json) =>
    CategoriesListData(
      categories: (json['categories'] as List<dynamic>?)
          ?.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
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
