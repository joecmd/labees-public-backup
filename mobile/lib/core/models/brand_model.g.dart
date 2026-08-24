// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandModel _$BrandModelFromJson(Map<String, dynamic> json) => BrandModel(
  id: json['id'] as String?,
  name: json['name'] as String?,
  description: json['description'] as String?,
  owner: brandOwnerFromJson(json['owner']),
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
  imageUrl: json['imageUrl'] as String?,
  logoUrl: json['logoUrl'] as String?,
  coverUrl: json['coverUrl'] as String?,
  contact: json['contact'] == null
      ? null
      : BrandContact.fromJson(json['contact'] as Map<String, dynamic>),
  membersIds: (json['members'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
);

BrandContact _$BrandContactFromJson(Map<String, dynamic> json) => BrandContact(
  phone: json['phone'] as String?,
  email: json['email'] as String?,
  whatsapp: json['whatsapp'] as String?,
);

BrandOwner _$BrandOwnerFromJson(Map<String, dynamic> json) => BrandOwner(
  id: json['id'] as String?,
  fullName: json['fullName'] as String?,
  email: json['email'] as String?,
  role: UserRole.fromString(json['role'] as String),
);
