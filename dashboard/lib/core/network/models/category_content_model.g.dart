// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_content_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryLocaleContent _$CategoryLocaleContentFromJson(
  Map<String, dynamic> json,
) => CategoryLocaleContent(
  name: json['name'] as String?,
  description: json['description'] as String?,
);

Map<String, dynamic> _$CategoryLocaleContentToJson(
  CategoryLocaleContent instance,
) => <String, dynamic>{
  'name': instance.name,
  'description': instance.description,
};

CategoryContent _$CategoryContentFromJson(Map<String, dynamic> json) =>
    CategoryContent(
      en: json['en'] == null
          ? null
          : CategoryLocaleContent.fromJson(json['en'] as Map<String, dynamic>),
      ar: json['ar'] == null
          ? null
          : CategoryLocaleContent.fromJson(json['ar'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CategoryContentToJson(CategoryContent instance) =>
    <String, dynamic>{'en': instance.en, 'ar': instance.ar};
