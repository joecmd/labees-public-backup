// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shipping_address_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShippingAddressModel _$ShippingAddressModelFromJson(
  Map<String, dynamic> json,
) => ShippingAddressModel(
  fullName: json['fullName'] as String,
  street: json['street'] as String,
  city: json['city'] as String,
  postalCode: json['postalCode'] as String?,
  country: json['country'] as String,
  phone: json['phone'] as String?,
);

Map<String, dynamic> _$ShippingAddressModelToJson(
  ShippingAddressModel instance,
) => <String, dynamic>{
  'fullName': instance.fullName,
  'street': instance.street,
  'city': instance.city,
  'postalCode': instance.postalCode,
  'country': instance.country,
  'phone': instance.phone,
};
