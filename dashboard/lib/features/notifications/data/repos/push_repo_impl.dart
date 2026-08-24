import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/notifications/data/apis/push_api_service.dart';
import 'package:labees_dashboard/features/notifications/data/models/broadcast_request_model.dart';

// Domain layer omitted: pure pass-through
class PushRepoImpl {
  final PushApiService _apiService;

  PushRepoImpl(this._apiService);

  Future<Either<ApiErrorHandler, Unit>> broadcast(
    BroadcastRequestModel body,
  ) async {
    try {
      await _apiService.broadcast(body);
      return const Right(unit);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
