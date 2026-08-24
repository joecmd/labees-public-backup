import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/notifications/domain/repos/notifications_repo.dart';

class MarkAllAsReadUsecase {
  final NotificationsRepo _repo;

  MarkAllAsReadUsecase(this._repo);

  Future<Either<ApiErrorHandler, void>> call() async {
    return await _repo.markAllNotificationsRead();
  }
}
