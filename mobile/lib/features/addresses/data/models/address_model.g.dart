// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddressModel _$AddressModelFromJson(Map<String, dynamic> json) => AddressModel(
  id: json['id'] as String?,
  city: json['city'] as String?,
  street: json['street'] as String?,
  buildingNumber: json['buildingNumber'] as String?,
  floor: json['floor'] as String?,
  isDefault: json['isDefault'] as bool?,
  coordinates: json['coordinates'] == null
      ? null
      : CoordinatesModel.fromJson(json['coordinates'] as Map<String, dynamic>),
  zone: json['zone'] as String?,
  apartmentNumber: json['apartmentNumber'] as String?,
  landmarks: json['landmarks'] as String?,
  propertyType: json['propertyType'] as String?,
  label: json['label'] as String?,
  district: json['district'] as String?,
  country: json['country'] as String?,
  area: json['area'] as String?,
  directions: json['directions'] as String?,
  fullName: json['fullName'] as String?,
  phone: json['phone'] as String?,
);

Map<String, dynamic> _$AddressModelToJson(AddressModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'city': instance.city,
      'street': instance.street,
      'buildingNumber': instance.buildingNumber,
      'floor': instance.floor,
      'isDefault': instance.isDefault,
      'coordinates': instance.coordinates,
      'zone': instance.zone,
      'apartmentNumber': instance.apartmentNumber,
      'landmarks': instance.landmarks,
      'propertyType': instance.propertyType,
      'label': instance.label,
      'district': instance.district,
      'country': instance.country,
      'area': instance.area,
      'directions': instance.directions,
      'fullName': instance.fullName,
      'phone': instance.phone,
    };
