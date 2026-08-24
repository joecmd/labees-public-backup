// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddressModel _$AddressModelFromJson(Map<String, dynamic> json) => AddressModel(
  id: json['id'] as String,
  city: json['city'] as String?,
  street: json['street'] as String?,
  buildingNumber: json['buildingNumber'] as String?,
  floor: json['floor'] as String?,
  isDefault: json['isDefault'] as bool,
);

Map<String, dynamic> _$AddressModelToJson(AddressModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'city': instance.city,
      'street': instance.street,
      'buildingNumber': instance.buildingNumber,
      'floor': instance.floor,
      'isDefault': instance.isDefault,
    };

AddressesListApiResponse _$AddressesListApiResponseFromJson(
  Map<String, dynamic> json,
) => AddressesListApiResponse(
  success: json['success'] as bool?,
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$AddressesListApiResponseToJson(
  AddressesListApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};

AddressDataWrapper _$AddressDataWrapperFromJson(Map<String, dynamic> json) =>
    AddressDataWrapper(
      address: json['address'] == null
          ? null
          : AddressModel.fromJson(json['address'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AddressDataWrapperToJson(AddressDataWrapper instance) =>
    <String, dynamic>{'address': instance.address};

AddressApiResponse _$AddressApiResponseFromJson(Map<String, dynamic> json) =>
    AddressApiResponse(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : AddressDataWrapper.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AddressApiResponseToJson(AddressApiResponse instance) =>
    <String, dynamic>{'success': instance.success, 'data': instance.data};
