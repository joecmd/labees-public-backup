import 'package:json_annotation/json_annotation.dart';

part 'address_model.g.dart';

@JsonSerializable()
class AddressModel {
  final String id;
  final String? city;
  final String? street;
  final String? buildingNumber;
  final String? floor;
  final bool isDefault;

  const AddressModel({
    required this.id,
    this.city,
    this.street,
    this.buildingNumber,
    this.floor,
    required this.isDefault,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) =>
      _$AddressModelFromJson(json);

  Map<String, dynamic> toJson() => _$AddressModelToJson(this);
}

/// Wraps `data: [...]` from `GET /addresses`.
@JsonSerializable()
class AddressesListApiResponse {
  final bool? success;
  final List<AddressModel>? data;

  const AddressesListApiResponse({this.success, this.data});

  factory AddressesListApiResponse.fromJson(Map<String, dynamic> json) =>
      _$AddressesListApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AddressesListApiResponseToJson(this);
}

/// Wraps `data.address` from `POST /addresses` and `PUT /addresses/:id`.
@JsonSerializable()
class AddressDataWrapper {
  final AddressModel? address;

  const AddressDataWrapper({this.address});

  factory AddressDataWrapper.fromJson(Map<String, dynamic> json) =>
      _$AddressDataWrapperFromJson(json);

  Map<String, dynamic> toJson() => _$AddressDataWrapperToJson(this);
}

@JsonSerializable()
class AddressApiResponse {
  final bool? success;
  final AddressDataWrapper? data;

  const AddressApiResponse({this.success, this.data});

  factory AddressApiResponse.fromJson(Map<String, dynamic> json) =>
      _$AddressApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AddressApiResponseToJson(this);
}
