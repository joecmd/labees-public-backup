// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_create_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VendorCreateRequestModel _$VendorCreateRequestModelFromJson(
  Map<String, dynamic> json,
) => VendorCreateRequestModel(
  fullName: json['fullName'] as String,
  email: json['email'] as String,
  password: json['password'] as String,
  confirmPassword: json['confirmPassword'] as String,
  phoneNumber: json['phoneNumber'] as String,
  gender: $enumDecode(_$GenderEnumMap, json['gender']),
  dob: json['dob'] as String,
);

Map<String, dynamic> _$VendorCreateRequestModelToJson(
  VendorCreateRequestModel instance,
) => <String, dynamic>{
  'fullName': instance.fullName,
  'email': instance.email,
  'password': instance.password,
  'confirmPassword': instance.confirmPassword,
  'phoneNumber': instance.phoneNumber,
  'gender': _$GenderEnumMap[instance.gender]!,
  'dob': instance.dob,
};

const _$GenderEnumMap = {Gender.male: 'male', Gender.female: 'female'};

CreateBrandOwnerApiResponse _$CreateBrandOwnerApiResponseFromJson(
  Map<String, dynamic> json,
) => CreateBrandOwnerApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : BrandOwnerDetailData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CreateBrandOwnerApiResponseToJson(
  CreateBrandOwnerApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
