// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateCategoryRequestModel _$CreateCategoryRequestModelFromJson(
  Map<String, dynamic> json,
) => CreateCategoryRequestModel(
  content: CategoryContent.fromJson(json['content'] as Map<String, dynamic>),
  slug: json['slug'] as String,
  imageUrl: json['imageUrl'] as String?,
  parentId: json['parentId'] as String?,
  sortOrder: (json['sortOrder'] as num?)?.toInt(),
);

Map<String, dynamic> _$CreateCategoryRequestModelToJson(
  CreateCategoryRequestModel instance,
) => <String, dynamic>{
  'content': instance.content,
  'slug': instance.slug,
  'imageUrl': ?instance.imageUrl,
  'parentId': ?instance.parentId,
  'sortOrder': ?instance.sortOrder,
};

UpdateCategoryRequestModel _$UpdateCategoryRequestModelFromJson(
  Map<String, dynamic> json,
) => UpdateCategoryRequestModel(
  content: json['content'] == null
      ? null
      : CategoryContent.fromJson(json['content'] as Map<String, dynamic>),
  slug: json['slug'] as String?,
  imageUrl: json['imageUrl'] as String?,
  isActive: json['isActive'] as bool?,
  sortOrder: (json['sortOrder'] as num?)?.toInt(),
);

Map<String, dynamic> _$UpdateCategoryRequestModelToJson(
  UpdateCategoryRequestModel instance,
) => <String, dynamic>{
  'content': ?instance.content,
  'slug': ?instance.slug,
  'imageUrl': ?instance.imageUrl,
  'isActive': ?instance.isActive,
  'sortOrder': ?instance.sortOrder,
};
