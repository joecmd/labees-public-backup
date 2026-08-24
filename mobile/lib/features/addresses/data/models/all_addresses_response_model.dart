import 'package:json_annotation/json_annotation.dart';
import 'address_model.dart';

part '../../../checkout/data/models/all_addresses_response_model.g.dart';

@JsonSerializable(createToJson: false)
class AllAddressesResponseModel {
  final bool? success;
  final List<AddressModel>? data;

  AllAddressesResponseModel({required this.success, required this.data});

  factory AllAddressesResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AllAddressesResponseModelFromJson(json);
}
