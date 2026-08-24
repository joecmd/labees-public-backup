import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/geocoding/data/apis/geocoding_api_service.dart';
import 'package:labees_dashboard/features/geocoding/data/models/geo_result_model.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class GeocodingRepoImpl {
  final GeocodingApiService _api;

  GeocodingRepoImpl(this._api);

  Future<Either<ApiErrorHandler, List<GeoResultModel>>> search(
    String query, {
    int limit = 5,
  }) async {
    try {
      final response = await _api.search(query, limit);
      return Right(response.data ?? const []);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, ReverseResultModel?>> reverse(
    double lat,
    double lng,
  ) async {
    try {
      final response = await _api.reverse(lat, lng);
      return Right(response.data);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
