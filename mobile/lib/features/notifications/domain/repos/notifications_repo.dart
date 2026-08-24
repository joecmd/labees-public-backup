import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/notifications/data/models/notifications_response_model.dart';

abstract class NotificationsRepo {
  Future<Either<ApiErrorHandler, NotificationsResponseModel>> getNotifications();
  Future<Either<ApiErrorHandler, void>> markAllNotificationsRead();
}
