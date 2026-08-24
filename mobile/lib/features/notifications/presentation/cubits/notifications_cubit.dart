import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:labees/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:labees/features/notifications/domain/usecases/mark_all_as_read_usecase.dart';
import 'package:labees/features/notifications/presentation/cubits/notifications_state.dart';

class NotificationsCubit extends SafeCubit<NotificationsState> {
  final GetNotificationsUsecase _getNotificationsUsecase;
  final MarkAllAsReadUsecase _markAllAsReadUsecase;

  NotificationsCubit(this._getNotificationsUsecase, this._markAllAsReadUsecase)
    : super(const NotificationsState.initial());

  Future<void> loadNotifications() async {
    emit(const NotificationsState.notificationsLoading());
    final result = await _getNotificationsUsecase();
    result.fold(
      (error) => emit(
        NotificationsState.notificationsError(
          error.apiErrorModel.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) {
        emit(NotificationsState.notificationsSuccess(data));
        // Fire and forget mark all as read
        _markAllAsReadUsecase();
      },
    );
  }
}
