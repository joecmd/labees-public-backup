import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/geocoding/data/models/geo_result_model.dart';
import 'package:retrofit/retrofit.dart';

part 'geocoding_api_service.g.dart';

/// Client for the backend geocoding proxy (`/geocoding/*`). The backend fronts
/// the provider (Nominatim) so no key is shipped and the provider is swappable.
@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class GeocodingApiService {
  factory GeocodingApiService(Dio dio, {String baseUrl}) = _GeocodingApiService;

  @GET('/geocoding/search')
  Future<GeoSearchApiResponse> search(
    @Query('q') String query,
    @Query('limit') int limit,
  );

  @GET('/geocoding/reverse')
  Future<GeoReverseApiResponse> reverse(
    @Query('lat') double lat,
    @Query('lng') double lng,
  );
}
