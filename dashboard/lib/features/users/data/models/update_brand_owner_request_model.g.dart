// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_brand_owner_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateBrandOwnerRequestModel _$UpdateBrandOwnerRequestModelFromJson(
  Map<String, dynamic> json,
) => UpdateBrandOwnerRequestModel(
  fullName: json['fullName'] as String?,
  phoneNumber: json['phoneNumber'] as String?,
  gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
);

Map<String, dynamic> _$UpdateBrandOwnerRequestModelToJson(
  UpdateBrandOwnerRequestModel instance,
) => <String, dynamic>{
  'fullName': ?instance.fullName,
  'phoneNumber': ?instance.phoneNumber,
  'gender': ?_$GenderEnumMap[instance.gender],
};

const _$GenderEnumMap = {Gender.male: 'male', Gender.female: 'female'};
