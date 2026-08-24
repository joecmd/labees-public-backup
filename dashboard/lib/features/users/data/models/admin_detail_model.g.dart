// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_detail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminDetailModel _$AdminDetailModelFromJson(Map<String, dynamic> json) =>
    AdminDetailModel(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      role: $enumDecode(_$UserRoleEnumMap, json['role']),
      phoneNumber: json['phoneNumber'] as String?,
      gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
      dob: json['dob'] == null ? null : DateTime.parse(json['dob'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$AdminDetailModelToJson(AdminDetailModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'email': instance.email,
      'role': _$UserRoleEnumMap[instance.role]!,
      'phoneNumber': instance.phoneNumber,
      'gender': _$GenderEnumMap[instance.gender],
      'dob': instance.dob?.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$UserRoleEnumMap = {
  UserRole.admin: 'admin',
  UserRole.superAdmin: 'super_admin',
  UserRole.brandOwner: 'brand_owner',
  UserRole.brandMember: 'brand_member',
  UserRole.customer: 'customer',
};

const _$GenderEnumMap = {Gender.male: 'male', Gender.female: 'female'};

AdminDetailData _$AdminDetailDataFromJson(Map<String, dynamic> json) =>
    AdminDetailData(
      user: json['user'] == null
          ? null
          : AdminDetailModel.fromJson(json['user'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AdminDetailDataToJson(AdminDetailData instance) =>
    <String, dynamic>{'user': instance.user};

AdminDetailApiResponse _$AdminDetailApiResponseFromJson(
  Map<String, dynamic> json,
) => AdminDetailApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : AdminDetailData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AdminDetailApiResponseToJson(
  AdminDetailApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
