// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geo_result_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GeoResultModel _$GeoResultModelFromJson(Map<String, dynamic> json) =>
    GeoResultModel(
      label: json['label'] as String,
      primary: json['primary'] as String,
      secondary: json['secondary'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );

Map<String, dynamic> _$GeoResultModelToJson(GeoResultModel instance) =>
    <String, dynamic>{
      'label': instance.label,
      'primary': instance.primary,
      'secondary': instance.secondary,
      'lat': instance.lat,
      'lng': instance.lng,
    };

GeoSearchApiResponse _$GeoSearchApiResponseFromJson(
  Map<String, dynamic> json,
) => GeoSearchApiResponse(
  success: json['success'] as bool?,
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => GeoResultModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$GeoSearchApiResponseToJson(
  GeoSearchApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};

ReverseResultModel _$ReverseResultModelFromJson(Map<String, dynamic> json) =>
    ReverseResultModel(
      formattedAddress: json['formattedAddress'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );

Map<String, dynamic> _$ReverseResultModelToJson(ReverseResultModel instance) =>
    <String, dynamic>{
      'formattedAddress': instance.formattedAddress,
      'lat': instance.lat,
      'lng': instance.lng,
    };

GeoReverseApiResponse _$GeoReverseApiResponseFromJson(
  Map<String, dynamic> json,
) => GeoReverseApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : ReverseResultModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$GeoReverseApiResponseToJson(
  GeoReverseApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
