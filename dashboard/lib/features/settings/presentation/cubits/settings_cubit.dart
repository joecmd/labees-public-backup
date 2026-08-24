import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees_dashboard/features/settings/data/models/update_notifications_request_model.dart';
import 'package:labees_dashboard/features/settings/data/models/update_payment_methods_request_model.dart';
import 'package:labees_dashboard/features/settings/data/models/update_settings_request_model.dart';
import 'package:labees_dashboard/features/settings/data/repos/settings_repo_impl.dart';
import 'package:labees_dashboard/features/settings/presentation/cubits/settings_state.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class SettingsCubit extends Cubit<SettingsState> {
  final SettingsRepoImpl _repo;

  SettingsCubit(this._repo) : super(const SettingsState.initial());

  Future<void> fetchSettings() async {
    emit(const SettingsState.settingsLoading());

    final result = await _repo.getSettings();

    result.fold(
      (error) => emit(
        SettingsState.settingsError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to load settings',
        ),
      ),
      (settings) => emit(SettingsState.settingsSuccess(settings)),
    );
  }

  Future<void> updateSettings(UpdateSettingsRequestModel request) async {
    emit(const SettingsState.updateLoading());

    final result = await _repo.updateSettings(request);

    result.fold(
      (error) => emit(
        SettingsState.updateError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to update settings',
        ),
      ),
      (settings) => emit(SettingsState.updateSuccess(settings)),
    );
  }

  Future<void> updatePaymentMethods(
    UpdatePaymentMethodsRequestModel request,
  ) async {
    emit(const SettingsState.paymentUpdateLoading());

    final result = await _repo.updatePaymentMethods(request);

    result.fold(
      (error) => emit(
        SettingsState.paymentUpdateError(
          message: error.apiErrorModel.errorMessage ??
              'Failed to update payment methods',
        ),
      ),
      (_) => emit(const SettingsState.paymentUpdateSuccess()),
    );
  }

  Future<void> updateNotifications(
    UpdateNotificationsRequestModel request,
  ) async {
    emit(const SettingsState.notifUpdateLoading());

    final result = await _repo.updateNotifications(request);

    result.fold(
      (error) => emit(
        SettingsState.notifUpdateError(
          message: error.apiErrorModel.errorMessage ??
              'Failed to update notification settings',
        ),
      ),
      (_) => emit(const SettingsState.notifUpdateSuccess()),
    );
  }
}
