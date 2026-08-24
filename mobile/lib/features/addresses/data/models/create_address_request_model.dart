import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/addresses/data/models/coordinates_model.dart';

part 'create_address_request_model.g.dart';

@JsonSerializable(createFactory: false, includeIfNull: false)
class CreateAddressRequestModel {
  final String? city;
  final String? street;
  final String? buildingNumber;
  final String? floor;
  final bool isDefault;
  // A confirmed map pin is the only required structured location field.
  final CoordinatesModel coordinates;
  final String? zone;
  final String? apartmentNumber;
  final String? landmarks;
  final String? propertyType;
  // The short form only requires an address name and delivery phone.
  final String label;
  final String? area;
  final String? fullName;
  final String phone;
  final String? district;
  final String? country;
  final String? directions;

  CreateAddressRequestModel({
    this.city,
    this.street,
    this.buildingNumber,
    this.floor,
    required this.isDefault,
    required this.coordinates,
    this.zone,
    required this.label,
    this.area,
    this.fullName,
    required this.phone,
    this.apartmentNumber,
    this.landmarks,
    this.propertyType,
    this.district,
    this.country,
    this.directions,
  });

  Map<String, dynamic> toJson() => _$CreateAddressRequestModelToJson(this);
}
