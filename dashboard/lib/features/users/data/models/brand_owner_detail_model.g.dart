// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_owner_detail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandSummaryModel _$BrandSummaryModelFromJson(Map<String, dynamic> json) =>
    BrandSummaryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      couponsEnabled: json['couponsEnabled'] as bool? ?? false,
    );

Map<String, dynamic> _$BrandSummaryModelToJson(BrandSummaryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'couponsEnabled': instance.couponsEnabled,
    };

BrandOwnerDetailModel _$BrandOwnerDetailModelFromJson(
  Map<String, dynamic> json,
) => BrandOwnerDetailModel(
  id: json['id'] as String,
  fullName: json['fullName'] as String,
  email: json['email'] as String,
  gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
  phoneNumber: json['phoneNumber'] as String?,
  dob: json['dob'] == null ? null : DateTime.parse(json['dob'] as String),
  role: $enumDecode(_$UserRoleEnumMap, json['role']),
  brandId: json['brandId'] as String?,
  brand: json['brand'] == null
      ? null
      : BrandSummaryModel.fromJson(json['brand'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$BrandOwnerDetailModelToJson(
  BrandOwnerDetailModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'email': instance.email,
  'gender': _$GenderEnumMap[instance.gender],
  'phoneNumber': instance.phoneNumber,
  'dob': instance.dob?.toIso8601String(),
  'role': _$UserRoleEnumMap[instance.role]!,
  'brandId': instance.brandId,
  'brand': instance.brand,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt?.toIso8601String(),
};

const _$GenderEnumMap = {Gender.male: 'male', Gender.female: 'female'};

const _$UserRoleEnumMap = {
  UserRole.admin: 'admin',
  UserRole.superAdmin: 'super_admin',
  UserRole.brandOwner: 'brand_owner',
  UserRole.brandMember: 'brand_member',
  UserRole.customer: 'customer',
};

BrandOwnerDetailData _$BrandOwnerDetailDataFromJson(
  Map<String, dynamic> json,
) => BrandOwnerDetailData(
  brandOwner: json['brandOwner'] == null
      ? null
      : BrandOwnerDetailModel.fromJson(
          json['brandOwner'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$BrandOwnerDetailDataToJson(
  BrandOwnerDetailData instance,
) => <String, dynamic>{'brandOwner': instance.brandOwner};

BrandOwnerDetailApiResponse _$BrandOwnerDetailApiResponseFromJson(
  Map<String, dynamic> json,
) => BrandOwnerDetailApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : BrandOwnerDetailData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$BrandOwnerDetailApiResponseToJson(
  BrandOwnerDetailApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
