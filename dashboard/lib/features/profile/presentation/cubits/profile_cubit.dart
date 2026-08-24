import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/core/network/upload_api_service.dart';
import 'package:labees_dashboard/core/network/upload_multipart_helper.dart';
import 'package:labees_dashboard/features/profile/data/models/change_password_request_model.dart';
import 'package:labees_dashboard/features/profile/data/models/create_address_request_model.dart';
import 'package:labees_dashboard/features/profile/data/models/update_profile_request_model.dart';
import 'package:labees_dashboard/features/profile/data/repos/profile_repo_impl.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_state.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepoImpl _repo;
  final UploadApiService _uploadApiService;

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController currentPasswordController =
      TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Address form controllers — owned by cubit, reset before each add/edit dialog.
  final TextEditingController cityController = TextEditingController();
  final TextEditingController streetController = TextEditingController();
  final TextEditingController buildingNumberController =
      TextEditingController();
  final TextEditingController floorController = TextEditingController();

  ProfileCubit(this._repo, this._uploadApiService)
      : super(const ProfileState.initial());

  Future<void> fetchProfile() async {
    emit(const ProfileState.profileLoading());

    final result = await _repo.fetchProfile();

    result.fold(
      (error) => emit(
        ProfileState.profileError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to load profile',
        ),
      ),
      (profile) {
        fullNameController.text = profile.fullName;
        phoneController.text = profile.phoneNumber ?? '';
        emit(ProfileState.profileSuccess(profile));
      },
    );
  }

  Future<void> updateProfile(UpdateProfileRequestModel request) async {
    emit(const ProfileState.updateLoading());

    final result = await _repo.updateProfile(request);

    result.fold(
      // FR-004: keep the user's edits in the controllers on error (do not reset).
      (error) => emit(
        ProfileState.updateError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to update profile',
        ),
      ),
      // FR-004: reflect the saved/normalized values immediately, no re-navigation.
      (profile) {
        fullNameController.text = profile.fullName;
        phoneController.text = profile.phoneNumber ?? '';
        emit(ProfileState.updateSuccess(profile));
      },
    );
  }

  // Upload avatar via shared UploadApiService, then chain-update profile URL.
  Future<void> uploadAvatar(XFile image) async {
    emit(const ProfileState.uploadLoading());

    try {
      final uploadResponse = await _uploadApiService.uploadImage(
        await multipartFromXFile(image),
      );
      final url = uploadResponse.url;
      final updateResult = await _repo.updateProfile(
        UpdateProfileRequestModel(avatarUrl: url),
      );
      updateResult.fold(
        (error) => emit(
          ProfileState.uploadError(
            message:
                error.apiErrorModel.errorMessage ?? 'Failed to save avatar',
          ),
        ),
        (profile) => emit(ProfileState.uploadSuccess(profile)),
      );
    } catch (e) {
      emit(
        ProfileState.uploadError(
          message:
              ApiErrorHandler.handle(e).apiErrorModel.errorMessage ??
              'Upload failed',
        ),
      );
    }
  }

  Future<void> changePassword(ChangePasswordRequestModel request) async {
    emit(const ProfileState.changePasswordLoading());

    final result = await _repo.changePassword(request);

    result.fold(
      (error) => emit(
        ProfileState.changePasswordError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to change password',
        ),
      ),
      (_) {
        currentPasswordController.clear();
        newPasswordController.clear();
        confirmPasswordController.clear();
        emit(const ProfileState.changePasswordSuccess());
      },
    );
  }

  Future<void> loadAddresses() async {
    emit(const ProfileState.addressesLoading());

    final result = await _repo.getAddresses();

    result.fold(
      (error) => emit(
        ProfileState.addressesError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to load addresses',
        ),
      ),
      (addresses) => emit(ProfileState.addressesSuccess(addresses)),
    );
  }

  /// Populates form controllers from [existing] for edit mode; clears them for add mode.
  void prepareAddressForm({required bool isEdit, String? city, String? street, String? buildingNumber, String? floor}) {
    cityController.text = isEdit ? (city ?? '') : '';
    streetController.text = isEdit ? (street ?? '') : '';
    buildingNumberController.text = isEdit ? (buildingNumber ?? '') : '';
    floorController.text = isEdit ? (floor ?? '') : '';
  }

  Future<void> saveAddress({String? addressId, required bool isDefault}) async {
    emit(const ProfileState.addressSaveLoading());

    final request = CreateAddressRequestModel(
      city: cityController.text.trim(),
      street: streetController.text.trim(),
      buildingNumber: buildingNumberController.text.trim().isEmpty
          ? null
          : buildingNumberController.text.trim(),
      floor: floorController.text.trim().isEmpty
          ? null
          : floorController.text.trim(),
      isDefault: isDefault,
    );

    final result = addressId == null
        ? await _repo.createAddress(request)
        : await _repo.updateAddress(addressId, request);

    result.fold(
      (error) => emit(
        ProfileState.addressSaveError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to save address',
        ),
      ),
      (_) => emit(const ProfileState.addressSaveSuccess()),
    );
  }

  Future<void> deleteAddress(String addressId) async {
    emit(const ProfileState.addressDeleteLoading());

    final result = await _repo.deleteAddress(addressId);

    result.fold(
      (error) => emit(
        ProfileState.addressDeleteError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to delete address',
        ),
      ),
      (_) => emit(const ProfileState.addressDeleteSuccess()),
    );
  }

  @override
  Future<void> close() {
    fullNameController.dispose();
    phoneController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    cityController.dispose();
    streetController.dispose();
    buildingNumberController.dispose();
    floorController.dispose();
    return super.close();
  }
}
