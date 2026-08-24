// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_location_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandCoordinates _$BrandCoordinatesFromJson(Map<String, dynamic> json) =>
    BrandCoordinates(
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$BrandCoordinatesToJson(BrandCoordinates instance) =>
    <String, dynamic>{'lat': ?instance.lat, 'lng': ?instance.lng};

BrandLocation _$BrandLocationFromJson(Map<String, dynamic> json) =>
    BrandLocation(
      address: json['address'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
      coordinates: json['coordinates'] == null
          ? null
          : BrandCoordinates.fromJson(
              json['coordinates'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$BrandLocationToJson(BrandLocation instance) =>
    <String, dynamic>{
      'address': ?instance.address,
      'city': ?instance.city,
      'country': ?instance.country,
      'coordinates': ?instance.coordinates,
    };
