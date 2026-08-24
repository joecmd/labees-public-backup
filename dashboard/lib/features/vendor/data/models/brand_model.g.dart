// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandModel _$BrandModelFromJson(Map<String, dynamic> json) => BrandModel(
  id: json['id'] as String,
  name: json['name'] == null
      ? null
      : BrandName.fromJson(json['name'] as Map<String, dynamic>),
  description: json['description'] == null
      ? null
      : BrandName.fromJson(json['description'] as Map<String, dynamic>),
  imageUrl: json['imageUrl'] as String?,
  logoUrl: json['logoUrl'] as String?,
  coverUrl: json['coverUrl'] as String?,
  owner: json['owner'] as String?,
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
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$BrandModelToJson(BrandModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'imageUrl': instance.imageUrl,
      'logoUrl': instance.logoUrl,
      'coverUrl': instance.coverUrl,
      'owner': instance.owner,
      'categoryIds': instance.categoryIds,
      'contact': instance.contact,
      'location': instance.location,
      'socialLinks': instance.socialLinks,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

GetMyBrandData _$GetMyBrandDataFromJson(Map<String, dynamic> json) =>
    GetMyBrandData(
      brand: BrandModel.fromJson(json['brand'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$GetMyBrandDataToJson(GetMyBrandData instance) =>
    <String, dynamic>{'brand': instance.brand};

GetMyBrandApiResponse _$GetMyBrandApiResponseFromJson(
  Map<String, dynamic> json,
) => GetMyBrandApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : GetMyBrandData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$GetMyBrandApiResponseToJson(
  GetMyBrandApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
