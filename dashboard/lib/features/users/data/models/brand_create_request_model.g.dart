// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_create_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandCreateRequestModel _$BrandCreateRequestModelFromJson(
  Map<String, dynamic> json,
) => BrandCreateRequestModel(
  name: BrandName.fromJson(json['name'] as Map<String, dynamic>),
  description: json['description'] == null
      ? null
      : BrandName.fromJson(json['description'] as Map<String, dynamic>),
  logoUrl: json['logoUrl'] as String?,
  categoryIds: (json['categoryIds'] as List<dynamic>)
      .map((e) => e as String)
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
  ownerId: json['ownerId'] as String,
  commissionPlan: $enumDecode(_$CommissionPlanEnumMap, json['commissionPlan']),
);

Map<String, dynamic> _$BrandCreateRequestModelToJson(
  BrandCreateRequestModel instance,
) => <String, dynamic>{
  'name': instance.name,
  'description': ?instance.description,
  'logoUrl': ?instance.logoUrl,
  'categoryIds': instance.categoryIds,
  'contact': ?instance.contact,
  'location': ?instance.location,
  'socialLinks': ?instance.socialLinks,
  'ownerId': instance.ownerId,
  'commissionPlan': _$CommissionPlanEnumMap[instance.commissionPlan]!,
};

const _$CommissionPlanEnumMap = {
  CommissionPlan.tier0: 'tier_0',
  CommissionPlan.tier10: 'tier_10',
  CommissionPlan.tier15: 'tier_15',
  CommissionPlan.tier20: 'tier_20',
  CommissionPlan.tier25: 'tier_25',
};
