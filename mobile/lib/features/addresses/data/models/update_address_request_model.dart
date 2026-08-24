import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/addresses/data/models/coordinates_model.dart';

part 'update_address_request_model.g.dart';

@JsonSerializable(createFactory: false, includeIfNull: false)
class UpdateAddressRequestModel {
  final String? city;
  final String? street;
  // These three visible optional fields deliberately serialize null. The
  // backend interprets null as "clear this value"; omitted hidden fields stay
  // untouched. Requiring them in the constructor makes that choice explicit.
  @JsonKey(includeIfNull: true)
  final String? buildingNumber;
  @JsonKey(includeIfNull: true)
  final String? floor;
  final bool? isDefault;
  // Location & ShipBee fields (Stage 2.1) — all optional on update.
  final CoordinatesModel? coordinates;
  final String? zone;
  final String? apartmentNumber;
  final String? landmarks;
  final String? propertyType;
  final String? label;
  final String? district;
  // Reference-form fields (Stage 2.5).
  final String? country;
  final String? area;
  @JsonKey(includeIfNull: true)
  final String? directions;
  final String? fullName;
  final String? phone;

  UpdateAddressRequestModel({
    this.city,
    this.street,
    required this.buildingNumber,
    required this.floor,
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
    required this.directions,
    this.fullName,
    this.phone,
  });

  Map<String, dynamic> toJson() => _$UpdateAddressRequestModelToJson(this);
}
