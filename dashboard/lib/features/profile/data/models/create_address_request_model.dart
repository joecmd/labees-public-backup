import 'package:json_annotation/json_annotation.dart';

part 'create_address_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class CreateAddressRequestModel {
  final String city;
  final String street;
  final String? buildingNumber;
  final String? floor;
  final bool isDefault;

  const CreateAddressRequestModel({
    required this.city,
    required this.street,
    this.buildingNumber,
    this.floor,
    required this.isDefault,
  });

  factory CreateAddressRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreateAddressRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateAddressRequestModelToJson(this);
}
