// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginUserModel _$LoginUserModelFromJson(Map<String, dynamic> json) =>
    LoginUserModel(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
      phoneNumber: json['phoneNumber'] as String?,
      dob: json['dob'] == null ? null : DateTime.parse(json['dob'] as String),
      role: $enumDecodeNullable(_$UserRoleEnumMap, json['role']),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$LoginUserModelToJson(LoginUserModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'email': instance.email,
      'gender': _$GenderEnumMap[instance.gender],
      'phoneNumber': instance.phoneNumber,
      'dob': instance.dob?.toIso8601String(),
      'role': _$UserRoleEnumMap[instance.role],
      'createdAt': instance.createdAt?.toIso8601String(),
    };

const _$GenderEnumMap = {Gender.male: 'male', Gender.female: 'female'};

const _$UserRoleEnumMap = {
  UserRole.admin: 'admin',
  UserRole.superAdmin: 'super_admin',
  UserRole.brandOwner: 'brand_owner',
  UserRole.brandMember: 'brand_member',
  UserRole.customer: 'customer',
};

LoginResponseModel _$LoginResponseModelFromJson(Map<String, dynamic> json) =>
    LoginResponseModel(
      user: LoginUserModel.fromJson(json['user'] as Map<String, dynamic>),
      token: json['token'] as String,
      brandSetupRequired: json['brandSetupRequired'] as bool? ?? false,
    );

Map<String, dynamic> _$LoginResponseModelToJson(LoginResponseModel instance) =>
    <String, dynamic>{
      'user': instance.user,
      'token': instance.token,
      'brandSetupRequired': instance.brandSetupRequired,
    };

LoginApiResponse _$LoginApiResponseFromJson(Map<String, dynamic> json) =>
    LoginApiResponse(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : LoginResponseModel.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$LoginApiResponseToJson(LoginApiResponse instance) =>
    <String, dynamic>{'success': instance.success, 'data': instance.data};
