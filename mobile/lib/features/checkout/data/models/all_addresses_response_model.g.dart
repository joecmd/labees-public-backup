// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../addresses/data/models/all_addresses_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AllAddressesResponseModel _$AllAddressesResponseModelFromJson(
  Map<String, dynamic> json,
) => AllAddressesResponseModel(
  success: json['success'] as bool?,
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);
