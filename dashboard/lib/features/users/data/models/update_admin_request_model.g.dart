// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_admin_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateAdminRequestModel _$UpdateAdminRequestModelFromJson(
  Map<String, dynamic> json,
) => UpdateAdminRequestModel(
  fullName: json['fullName'] as String?,
  email: json['email'] as String?,
  password: json['password'] as String?,
  role: $enumDecodeNullable(_$UserRoleEnumMap, json['role']),
);

Map<String, dynamic> _$UpdateAdminRequestModelToJson(
  UpdateAdminRequestModel instance,
) => <String, dynamic>{
  'fullName': ?instance.fullName,
  'email': ?instance.email,
  'password': ?instance.password,
  'role': ?_$UserRoleEnumMap[instance.role],
};

const _$UserRoleEnumMap = {
  UserRole.admin: 'admin',
  UserRole.superAdmin: 'super_admin',
  UserRole.brandOwner: 'brand_owner',
  UserRole.brandMember: 'brand_member',
  UserRole.customer: 'customer',
};
