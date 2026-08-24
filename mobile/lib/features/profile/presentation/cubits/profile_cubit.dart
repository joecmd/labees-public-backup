import 'package:flutter/material.dart';
import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/features/profile/domain/entities/user_entity.dart';
import 'package:labees/features/profile/data/models/change_password_request_body_model.dart';
import 'package:labees/features/profile/data/models/update_profile_request_body_model.dart';
import 'package:labees/features/profile/domain/usecases/change_password_usecase.dart';
import 'package:labees/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:labees/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:labees/features/profile/presentation/cubits/profile_state.dart';

class ProfileCubit extends SafeCubit<ProfileState> {
  final UpdateProfileUsecase _updateProfileUsecase;
  final ChangePasswordUsecase _changePasswordUsecase;
  final GetProfileUsecase _getProfileUsecase;

  ProfileCubit(
    this._updateProfileUsecase,
    this._changePasswordUsecase,
    this._getProfileUsecase,
  ) : super(ProfileState.initial());

  @override
  Future<void> close() {
    // dispose Profile
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    return super.close();
  }

  String selectedLanguage = ''; // TODO: Find a better way to store this

  // Language Selection
  void selectLanguage() {
    emit(ProfileState.languageSuccess(selectedLanguage));
  }

  // Edit Profile
  final editProfileFormKey = GlobalKey<FormState>();
  final changePasswordFormKey = GlobalKey<FormState>();
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Get Profile
  Future<void> getUserProfile() async {
    emit(ProfileState.getProfileLoading());
    final getProfileResult = await _getProfileUsecase.call();
    getProfileResult.fold(
      (failure) => emit(
        ProfileState.getProfileError(
          failure.apiErrorModel.errorMessage ?? "Unknown Error",
        ),
      ),
      (user) {
        emit(ProfileState.getProfileSuccess());
      },
    );
  }

  // Update Profile
  Future<void> updateProfile() async {
    emit(ProfileState.updateProfileLoading());
    final updateProfileResult = await _updateProfileUsecase.call(
      UpdateProfileRequestBodyModel(fullName: fullNameController.text),
    );
    updateProfileResult.fold(
      (failure) => emit(
        ProfileState.updateProfileError(
          failure.apiErrorModel.errorMessage ?? "Unknown Error",
        ),
      ),
      (updatedUser) {
        emit(ProfileState.updateProfileSuccess(updatedUser));
      },
    );
  }

  // Update Password
  Future<void> changePassword() async {
    emit(ProfileState.updateProfileLoading());
    final changePasswordResult = await _changePasswordUsecase.call(
      ChangePasswordRequestBodyModel(
        currentPassword: currentPasswordController.text,
        newPassword: newPasswordController.text,
        confirmPassword: confirmPasswordController.text,
      ),
    );

    changePasswordResult.fold(
      (failure) => emit(
        ProfileState.updateProfileError(
          failure.apiErrorModel.errorMessage ?? "Unknown Error",
        ),
      ),
      (success) {
        emit(ProfileState.updateProfileSuccess(success.data.message));
      },
    );
  }

  Future<void> logout() async {
    emit(const ProfileState.logoutLoading());
    // Also sign out of the Google SDK so a later Google sign-in shows the
    // account picker instead of silently reusing the last account.
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    await SharedPrefHelper.clearAllSecuredData();
    await SharedPrefHelper.clearAllData();
    // Reset the in-memory user to a guest default.
    SharedPrefHelper.user = UserEntity.empty();
    emit(const ProfileState.logoutSuccess());
  }
}
