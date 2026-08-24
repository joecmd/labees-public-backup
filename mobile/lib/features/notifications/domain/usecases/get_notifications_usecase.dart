import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/notifications/data/models/notifications_response_model.dart';
import 'package:labees/features/notifications/domain/repos/notifications_repo.dart';

class GetNotificationsUsecase {
  final NotificationsRepo _repo;

  GetNotificationsUsecase(this._repo);

  Future<Either<ApiErrorHandler, NotificationsResponseModel>> call() async {
    return await _repo.getNotifications();
  }
}
