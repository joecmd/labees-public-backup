import 'package:json_annotation/json_annotation.dart';

part 'coordinates_model.g.dart';

/// `{lat, lng}` delivery-address coordinates (Stage 2.1). Stored/sent as an
/// object; the backend converts to ShipBee's "lat,lng" string on booking.
@JsonSerializable()
class CoordinatesModel {
  final double lat;
  final double lng;

  const CoordinatesModel({required this.lat, required this.lng});

  factory CoordinatesModel.fromJson(Map<String, dynamic> json) =>
      _$CoordinatesModelFromJson(json);

  Map<String, dynamic> toJson() => _$CoordinatesModelToJson(this);
}
