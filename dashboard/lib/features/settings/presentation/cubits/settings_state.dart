import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/features/settings/data/models/admin_settings_model.dart';

part 'settings_state.freezed.dart';

@freezed
sealed class SettingsState with _$SettingsState {
  const factory SettingsState.initial() = _Initial;

  // — Fetch Settings —
  const factory SettingsState.settingsLoading() = SettingsFetchLoading;
  const factory SettingsState.settingsSuccess(AdminSettingsModel settings) =
      SettingsFetchSuccess;
  const factory SettingsState.settingsError({required String message}) =
      SettingsFetchError;

  // — Update General Settings —
  const factory SettingsState.updateLoading() = SettingsUpdateLoading;
  const factory SettingsState.updateSuccess(AdminSettingsModel settings) =
      SettingsUpdateSuccess;
  const factory SettingsState.updateError({required String message}) =
      SettingsUpdateError;

  // — Update Payment Methods —
  const factory SettingsState.paymentUpdateLoading() =
      SettingsPaymentUpdateLoading;
  const factory SettingsState.paymentUpdateSuccess() =
      SettingsPaymentUpdateSuccess;
  const factory SettingsState.paymentUpdateError({required String message}) =
      SettingsPaymentUpdateError;

  // — Update Notifications —
  const factory SettingsState.notifUpdateLoading() =
      SettingsNotifUpdateLoading;
  const factory SettingsState.notifUpdateSuccess() =
      SettingsNotifUpdateSuccess;
  const factory SettingsState.notifUpdateError({required String message}) =
      SettingsNotifUpdateError;
}
