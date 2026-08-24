import 'package:json_annotation/json_annotation.dart';

part 'geo_result_model.g.dart';

/// One autocomplete result from `GET /geocoding/search`.
@JsonSerializable()
class GeoResultModel {
  final String label;
  final String primary;
  final String secondary;
  final double lat;
  final double lng;

  const GeoResultModel({
    required this.label,
    required this.primary,
    required this.secondary,
    required this.lat,
    required this.lng,
  });

  factory GeoResultModel.fromJson(Map<String, dynamic> json) =>
      _$GeoResultModelFromJson(json);

  Map<String, dynamic> toJson() => _$GeoResultModelToJson(this);
}

/// `{ success, data: GeoResultModel[] }`.
@JsonSerializable()
class GeoSearchApiResponse {
  final bool? success;
  final List<GeoResultModel>? data;

  const GeoSearchApiResponse({this.success, this.data});

  factory GeoSearchApiResponse.fromJson(Map<String, dynamic> json) =>
      _$GeoSearchApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GeoSearchApiResponseToJson(this);
}

/// `data` of `GET /geocoding/reverse` (nullable when no address resolves).
@JsonSerializable()
class ReverseResultModel {
  final String formattedAddress;
  final double lat;
  final double lng;

  const ReverseResultModel({
    required this.formattedAddress,
    required this.lat,
    required this.lng,
  });

  factory ReverseResultModel.fromJson(Map<String, dynamic> json) =>
      _$ReverseResultModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReverseResultModelToJson(this);
}

/// `{ success, data: ReverseResultModel? }`.
@JsonSerializable()
class GeoReverseApiResponse {
  final bool? success;
  final ReverseResultModel? data;

  const GeoReverseApiResponse({this.success, this.data});

  factory GeoReverseApiResponse.fromJson(Map<String, dynamic> json) =>
      _$GeoReverseApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GeoReverseApiResponseToJson(this);
}
