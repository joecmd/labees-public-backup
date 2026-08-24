// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shipping_address_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShippingAddressModel _$ShippingAddressModelFromJson(
  Map<String, dynamic> json,
) => ShippingAddressModel(
  fullName: json['fullName'] as String?,
  street: json['street'] as String?,
  city: json['city'] as String?,
  postalCode: json['postalCode'] as String?,
  country: json['country'] as String?,
  phone: json['phone'] as String?,
  coordinates: json['coordinates'] == null
      ? null
      : CoordinatesModel.fromJson(json['coordinates'] as Map<String, dynamic>),
  zone: json['zone'] as String?,
  buildingNumber: json['buildingNumber'] as String?,
  floor: json['floor'] as String?,
  label: json['label'] as String?,
  landmarks: json['landmarks'] as String?,
);

Map<String, dynamic> _$ShippingAddressModelToJson(
  ShippingAddressModel instance,
) => <String, dynamic>{
  'fullName': ?instance.fullName,
  'street': ?instance.street,
  'city': ?instance.city,
  'postalCode': ?instance.postalCode,
  'country': ?instance.country,
  'phone': ?instance.phone,
  'coordinates': ?instance.coordinates,
  'zone': ?instance.zone,
  'buildingNumber': ?instance.buildingNumber,
  'floor': ?instance.floor,
  'label': ?instance.label,
  'landmarks': ?instance.landmarks,
};
