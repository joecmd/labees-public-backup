import 'package:dio/dio.dart';

class LocationSearchResult {
  const LocationSearchResult({
    required this.latitude,
    required this.longitude,
    required this.displayName,
  });

  final double latitude;
  final double longitude;
  final String displayName;

  factory LocationSearchResult.fromJson(Map<String, dynamic> json) {
    return LocationSearchResult(
      latitude: double.parse(json['lat'].toString()),
      longitude: double.parse(json['lon'].toString()),
      displayName: json['display_name']?.toString().trim() ?? '',
    );
  }
}

/// Lightweight Qatar place search backed by OpenStreetMap Nominatim.
///
/// Requests are deliberately made only after the UI debounce and are limited
/// to Qatar. No API key or user data is sent.
class LocationSearchService {
  LocationSearchService({Dio? dio})
    : _dio = dio ?? Dio(BaseOptions(baseUrl: _baseUrl));

  static const _baseUrl = 'https://nominatim.openstreetmap.org';
  static const _userAgent = 'Labees/1.0 (contact: support@labees.com)';

  final Dio _dio;

  Future<List<LocationSearchResult>> search(
    String query, {
    required String languageCode,
  }) async {
    final response = await _dio.get<List<dynamic>>(
      '/search',
      queryParameters: {
        'q': query.trim(),
        'format': 'jsonv2',
        'addressdetails': 1,
        'countrycodes': 'qa',
        'limit': 5,
      },
      options: Options(
        headers: {'Accept-Language': languageCode, 'User-Agent': _userAgent},
      ),
    );

    return (response.data ?? const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(LocationSearchResult.fromJson)
        .where((result) => result.displayName.isNotEmpty)
        .toList(growable: false);
  }

  Future<LocationSearchResult?> reverse(
    double latitude,
    double longitude, {
    required String languageCode,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/reverse',
      queryParameters: {
        'lat': latitude,
        'lon': longitude,
        'format': 'jsonv2',
        'zoom': 18,
      },
      options: Options(
        headers: {'Accept-Language': languageCode, 'User-Agent': _userAgent},
      ),
    );
    final data = response.data;
    if (data == null || data['display_name'] == null) return null;
    return LocationSearchResult.fromJson(data);
  }
}
