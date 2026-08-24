// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address_mutation_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddressMutationResponseModel _$AddressMutationResponseModelFromJson(
  Map<String, dynamic> json,
) => AddressMutationResponseModel(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : AddressMutationDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

AddressMutationDataModel _$AddressMutationDataModelFromJson(
  Map<String, dynamic> json,
) => AddressMutationDataModel(
  address: json['address'] == null
      ? null
      : AddressModel.fromJson(json['address'] as Map<String, dynamic>),
);
