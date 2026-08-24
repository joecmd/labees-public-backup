import 'package:json_annotation/json_annotation.dart';

import 'address_model.dart';

part 'address_mutation_response_model.g.dart';

@JsonSerializable(createToJson: false)
class AddressMutationResponseModel {
  final bool? success;
  final AddressMutationDataModel? data;

  const AddressMutationResponseModel({this.success, this.data});

  factory AddressMutationResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AddressMutationResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class AddressMutationDataModel {
  final AddressModel? address;

  const AddressMutationDataModel({this.address});

  factory AddressMutationDataModel.fromJson(Map<String, dynamic> json) =>
      _$AddressMutationDataModelFromJson(json);
}
