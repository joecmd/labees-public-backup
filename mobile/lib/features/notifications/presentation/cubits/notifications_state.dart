import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees/features/notifications/data/models/notifications_response_model.dart';

part 'notifications_state.freezed.dart';

@freezed
class NotificationsState with _$NotificationsState {
  const factory NotificationsState.initial() = _Initial;
  
  const factory NotificationsState.notificationsLoading() = NotificationsLoading;
  const factory NotificationsState.notificationsSuccess(NotificationsResponseModel data) = NotificationsSuccess;
  const factory NotificationsState.notificationsError(String message) = NotificationsError;
  
  const factory NotificationsState.markAllReadLoading() = MarkAllReadLoading;
  const factory NotificationsState.markAllReadSuccess() = MarkAllReadSuccess;
  const factory NotificationsState.markAllReadError(String message) = MarkAllReadError;
}
