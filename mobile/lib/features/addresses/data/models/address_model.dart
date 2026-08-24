import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/addresses/data/models/coordinates_model.dart';

part 'address_model.g.dart';

@JsonSerializable()
class AddressModel {
  final String? id;
  final String? city;
  final String? street;
  final String? buildingNumber;
  final String? floor;
  final bool? isDefault;
  // Location & ShipBee fields (Stage 2.1).
  final CoordinatesModel? coordinates;
  final String? zone;
  final String? apartmentNumber;
  final String? landmarks;
  final String? propertyType;
  final String? label;
  final String? district;
  // Reference-form fields (Stage 2.5). `label` = "Address Name" (Home/Work).
  final String? country;
  final String? area;
  final String? directions;
  final String? fullName;
  final String? phone;

  AddressModel({
    this.id,
    this.city,
    this.street,
    this.buildingNumber,
    this.floor,
    this.isDefault,
    this.coordinates,
    this.zone,
    this.apartmentNumber,
    this.landmarks,
    this.propertyType,
    this.label,
    this.district,
    this.country,
    this.area,
    this.directions,
    this.fullName,
    this.phone,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) =>
      _$AddressModelFromJson(json);

  Map<String, dynamic> toJson() => _$AddressModelToJson(this);
}
