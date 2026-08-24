import 'package:json_annotation/json_annotation.dart';

part 'brand_location_model.g.dart';

@JsonSerializable(includeIfNull: false)
class BrandCoordinates {
  final double? lat;
  final double? lng;

  const BrandCoordinates({this.lat, this.lng});

  factory BrandCoordinates.fromJson(Map<String, dynamic> json) =>
      _$BrandCoordinatesFromJson(json);

  Map<String, dynamic> toJson() => _$BrandCoordinatesToJson(this);
}

@JsonSerializable(includeIfNull: false)
class BrandLocation {
  final String? address;
  final String? city;
  final String? country;
  final BrandCoordinates? coordinates;

  const BrandLocation({this.address, this.city, this.country, this.coordinates});

  factory BrandLocation.fromJson(Map<String, dynamic> json) =>
      _$BrandLocationFromJson(json);

  Map<String, dynamic> toJson() => _$BrandLocationToJson(this);
}
