// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_customer_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateCustomerRequestModel _$UpdateCustomerRequestModelFromJson(
  Map<String, dynamic> json,
) => UpdateCustomerRequestModel(
  fullName: json['fullName'] as String?,
  email: json['email'] as String?,
  phoneNumber: json['phoneNumber'] as String?,
  gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
);

Map<String, dynamic> _$UpdateCustomerRequestModelToJson(
  UpdateCustomerRequestModel instance,
) => <String, dynamic>{
  'fullName': instance.fullName,
  'email': instance.email,
  'phoneNumber': instance.phoneNumber,
  'gender': _$GenderEnumMap[instance.gender],
};

const _$GenderEnumMap = {Gender.male: 'male', Gender.female: 'female'};
