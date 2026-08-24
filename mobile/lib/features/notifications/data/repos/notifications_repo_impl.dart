import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/notifications/data/apis/notifications_api_service.dart';
import 'package:labees/features/notifications/data/models/notifications_response_model.dart';
import 'package:labees/features/notifications/domain/repos/notifications_repo.dart';

class NotificationsRepoImpl implements NotificationsRepo {
  final NotificationsApiService _apiService;

  NotificationsRepoImpl(this._apiService);

  @override
  Future<Either<ApiErrorHandler, NotificationsResponseModel>>
  getNotifications() async {
    // try {
    final response = await _apiService.getNotifications();
    return Right(response);
    // } catch (e) {
    //   return Left(ApiErrorHandler.handle(e));
    // }
  }

  @override
  Future<Either<ApiErrorHandler, void>> markAllNotificationsRead() async {
    try {
      await _apiService.markAllNotificationsRead();
      return const Right(null); // Return void in Right
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
