import 'package:dio/dio.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:retrofit/retrofit.dart';
import 'package:labees/features/notifications/data/apis/notifications_api_constants.dart';
import 'package:labees/features/notifications/data/models/notifications_response_model.dart';
// Note: Notification settings models are implemented in Phase 5 / User Story 2.
// We use dynamic here to satisfy task T003 without violating dependency rules.

part 'notifications_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class NotificationsApiService {
  factory NotificationsApiService(Dio dio, {String? baseUrl}) =
      _NotificationsApiService;

  @GET(NotificationsApiConstants.getNotifications)
  Future<NotificationsResponseModel> getNotifications();

  @PATCH(NotificationsApiConstants.markNotificationRead)
  Future<void> markNotificationRead(
    @Path('notificationId') String notificationId,
  );

  @PATCH(NotificationsApiConstants.markAllRead)
  Future<void> markAllNotificationsRead();

  @GET(NotificationsApiConstants.getSettings)
  Future<dynamic> getNotificationSettings();

  @PATCH(NotificationsApiConstants.updateSettings)
  Future<dynamic> updateNotificationSettings(
    @Body() dynamic settings,
  );
}
