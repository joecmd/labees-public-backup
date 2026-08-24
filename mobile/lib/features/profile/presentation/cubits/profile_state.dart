import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_state.freezed.dart';

@freezed
class ProfileState<T> with _$ProfileState {
  const factory ProfileState.initial() = _Initial;

  // get Profile
  const factory ProfileState.getProfileLoading() = GetProfileLoading;
  const factory ProfileState.getProfileSuccess() = GetProfileSuccess;
  const factory ProfileState.getProfileError(String message) = GetProfileError;

  // update Profile
  const factory ProfileState.updateProfileLoading() = UpdateProfileLoading;
  const factory ProfileState.updateProfileSuccess(String message) = UpdateProfileSuccess;
  const factory ProfileState.updateProfileError(String message) = UpdateProfileError;

  // Language Selection
  const factory ProfileState.languageSuccess(String selectedLanguage) = LanguageSuccess;

  // Logout
  const factory ProfileState.logoutLoading() = LogoutLoading;
  const factory ProfileState.logoutSuccess() = LogoutSuccess;
}