// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_address_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateAddressRequestModel _$CreateAddressRequestModelFromJson(
  Map<String, dynamic> json,
) => CreateAddressRequestModel(
  city: json['city'] as String,
  street: json['street'] as String,
  buildingNumber: json['buildingNumber'] as String?,
  floor: json['floor'] as String?,
  isDefault: json['isDefault'] as bool,
);

Map<String, dynamic> _$CreateAddressRequestModelToJson(
  CreateAddressRequestModel instance,
) => <String, dynamic>{
  'city': instance.city,
  'street': instance.street,
  'buildingNumber': ?instance.buildingNumber,
  'floor': ?instance.floor,
  'isDefault': instance.isDefault,
};
