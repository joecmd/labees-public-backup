// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_brand_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateBrandRequestModel _$UpdateBrandRequestModelFromJson(
  Map<String, dynamic> json,
) => UpdateBrandRequestModel(
  name: json['name'] == null
      ? null
      : BrandName.fromJson(json['name'] as Map<String, dynamic>),
  description: json['description'] == null
      ? null
      : BrandName.fromJson(json['description'] as Map<String, dynamic>),
  imageUrl: json['imageUrl'] as String?,
  logoUrl: json['logoUrl'] as String?,
  coverUrl: json['coverUrl'] as String?,
  categoryIds: (json['categoryIds'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  contact: json['contact'] == null
      ? null
      : BrandContact.fromJson(json['contact'] as Map<String, dynamic>),
  location: json['location'] == null
      ? null
      : BrandLocation.fromJson(json['location'] as Map<String, dynamic>),
  socialLinks: (json['socialLinks'] as List<dynamic>?)
      ?.map((e) => SocialLink.fromJson(e as Map<String, dynamic>))
      .toList(),
  onboardingComplete: json['onboardingComplete'] as bool?,
);

Map<String, dynamic> _$UpdateBrandRequestModelToJson(
  UpdateBrandRequestModel instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'description': ?instance.description,
  'imageUrl': ?instance.imageUrl,
  'logoUrl': ?instance.logoUrl,
  'coverUrl': ?instance.coverUrl,
  'categoryIds': ?instance.categoryIds,
  'contact': ?instance.contact,
  'location': ?instance.location,
  'socialLinks': ?instance.socialLinks,
  'onboardingComplete': ?instance.onboardingComplete,
};

UpdateBrandApiResponse _$UpdateBrandApiResponseFromJson(
  Map<String, dynamic> json,
) => UpdateBrandApiResponse(success: json['success'] as bool?);

Map<String, dynamic> _$UpdateBrandApiResponseToJson(
  UpdateBrandApiResponse instance,
) => <String, dynamic>{'success': instance.success};
