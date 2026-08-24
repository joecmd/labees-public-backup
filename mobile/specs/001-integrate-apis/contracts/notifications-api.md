# Contract: Notifications API

**Feature**: `001-integrate-apis` | **File**: `lib/features/notifications/data/apis/notifications_api_service.dart`

```dart
@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class NotificationsApiService {
  factory NotificationsApiService(Dio dio) = _NotificationsApiService;

  @GET(NotificationsApiConstants.getNotifications)
  Future<NotificationsResponseModel> getNotifications();

  @PUT(NotificationsApiConstants.markNotificationRead)
  Future<void> markNotificationRead(
    @Path('notificationId') String notificationId,
  );

  @PUT(NotificationsApiConstants.markAllRead)
  Future<void> markAllNotificationsRead();

  @GET(NotificationsApiConstants.getSettings)
  Future<NotificationSettingsResponseModel> getNotificationSettings();

  @PUT(NotificationsApiConstants.updateSettings)
  @Body()
  Future<NotificationSettingsResponseModel> updateNotificationSettings(
    @Body() NotificationSettingsModel settings,
  );
}
```

**Constants** (`lib/features/notifications/data/apis/notifications_api_constants.dart`):
```dart
class NotificationsApiConstants {
  static const String getNotifications    = '/notifications';
  static const String markNotificationRead = '/notifications/{notificationId}/read';
  static const String markAllRead         = '/notifications/read-all';
  static const String getSettings         = '/notifications/settings';
  static const String updateSettings      = '/notifications/settings';
}
```

**Repository Interface** (`lib/features/notifications/domain/repos/notifications_repo.dart`):
```dart
abstract class NotificationsRepo {
  Future<Either<ApiErrorModel, NotificationsResponseModel>> getNotifications();
  Future<Either<ApiErrorModel, void>> markNotificationRead(String notificationId);
  Future<Either<ApiErrorModel, void>> markAllNotificationsRead();
  Future<Either<ApiErrorModel, NotificationSettingsResponseModel>> getNotificationSettings();
  Future<Either<ApiErrorModel, NotificationSettingsResponseModel>> updateNotificationSettings(NotificationSettingsModel settings);
}
```
