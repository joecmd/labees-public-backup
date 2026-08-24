// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_user_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateUserRequestModel _$CreateUserRequestModelFromJson(
  Map<String, dynamic> json,
) => CreateUserRequestModel(
  fullName: json['fullName'] as String,
  email: json['email'] as String,
  password: json['password'] as String,
  confirmPassword: json['confirmPassword'] as String,
  phoneNumber: json['phoneNumber'] as String,
  gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
  dob: json['dob'] as String?,
  role: $enumDecode(_$UserRoleEnumMap, json['role']),
);

Map<String, dynamic> _$CreateUserRequestModelToJson(
  CreateUserRequestModel instance,
) => <String, dynamic>{
  'fullName': instance.fullName,
  'email': instance.email,
  'password': instance.password,
  'confirmPassword': instance.confirmPassword,
  'phoneNumber': instance.phoneNumber,
  'gender': ?_$GenderEnumMap[instance.gender],
  'dob': ?instance.dob,
  'role': _$UserRoleEnumMap[instance.role]!,
};

const _$GenderEnumMap = {Gender.male: 'male', Gender.female: 'female'};

const _$UserRoleEnumMap = {
  UserRole.admin: 'admin',
  UserRole.superAdmin: 'super_admin',
  UserRole.brandOwner: 'brand_owner',
  UserRole.brandMember: 'brand_member',
  UserRole.customer: 'customer',
};

CreateUserResponseModel _$CreateUserResponseModelFromJson(
  Map<String, dynamic> json,
) => CreateUserResponseModel(
  id: json['id'] as String,
  fullName: json['fullName'] as String,
  email: json['email'] as String,
);

Map<String, dynamic> _$CreateUserResponseModelToJson(
  CreateUserResponseModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'email': instance.email,
};

CreateUserResponseDataModel _$CreateUserResponseDataModelFromJson(
  Map<String, dynamic> json,
) => CreateUserResponseDataModel(
  user: json['user'] == null
      ? null
      : CreateUserResponseModel.fromJson(json['user'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CreateUserResponseDataModelToJson(
  CreateUserResponseDataModel instance,
) => <String, dynamic>{'user': instance.user};

CreateUserApiResponse _$CreateUserApiResponseFromJson(
  Map<String, dynamic> json,
) => CreateUserApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : CreateUserResponseDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$CreateUserApiResponseToJson(
  CreateUserApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
