// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_name_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandNameLocale _$BrandNameLocaleFromJson(Map<String, dynamic> json) =>
    BrandNameLocale(
      name: json['name'] as String?,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$BrandNameLocaleToJson(BrandNameLocale instance) =>
    <String, dynamic>{
      'name': instance.name,
      'description': instance.description,
    };

BrandName _$BrandNameFromJson(Map<String, dynamic> json) => BrandName(
  en: json['en'] == null
      ? null
      : BrandNameLocale.fromJson(json['en'] as Map<String, dynamic>),
  ar: json['ar'] == null
      ? null
      : BrandNameLocale.fromJson(json['ar'] as Map<String, dynamic>),
);

Map<String, dynamic> _$BrandNameToJson(BrandName instance) => <String, dynamic>{
  'en': instance.en,
  'ar': instance.ar,
};
