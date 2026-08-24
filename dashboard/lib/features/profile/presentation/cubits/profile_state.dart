import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/features/profile/data/models/address_model.dart';
import 'package:labees_dashboard/features/profile/data/models/profile_user_model.dart';

part 'profile_state.freezed.dart';

@freezed
sealed class ProfileState with _$ProfileState {
  const factory ProfileState.initial() = _Initial;

  // — Fetch Profile —
  const factory ProfileState.profileLoading() = ProfileFetchLoading;
  const factory ProfileState.profileSuccess(ProfileUserModel profile) =
      ProfileFetchSuccess;
  const factory ProfileState.profileError({required String message}) =
      ProfileFetchError;

  // — Update Profile —
  const factory ProfileState.updateLoading() = ProfileUpdateLoading;
  const factory ProfileState.updateSuccess(ProfileUserModel profile) =
      ProfileUpdateSuccess;
  const factory ProfileState.updateError({required String message}) =
      ProfileUpdateError;

  // — Upload Avatar —
  const factory ProfileState.uploadLoading() = ProfileUploadLoading;
  const factory ProfileState.uploadSuccess(ProfileUserModel profile) =
      ProfileUploadSuccess;
  const factory ProfileState.uploadError({required String message}) =
      ProfileUploadError;

  // — Change Password —
  const factory ProfileState.changePasswordLoading() =
      ProfileChangePasswordLoading;
  const factory ProfileState.changePasswordSuccess() =
      ProfileChangePasswordSuccess;
  const factory ProfileState.changePasswordError({required String message}) =
      ProfileChangePasswordError;

  // — Addresses List —
  const factory ProfileState.addressesLoading() = ProfileAddressesLoading;
  const factory ProfileState.addressesSuccess(List<AddressModel> addresses) =
      ProfileAddressesSuccess;
  const factory ProfileState.addressesError({required String message}) =
      ProfileAddressesError;

  // — Address Save (create / update) —
  const factory ProfileState.addressSaveLoading() = ProfileAddressSaveLoading;
  const factory ProfileState.addressSaveSuccess() = ProfileAddressSaveSuccess;
  const factory ProfileState.addressSaveError({required String message}) =
      ProfileAddressSaveError;

  // — Address Delete —
  const factory ProfileState.addressDeleteLoading() =
      ProfileAddressDeleteLoading;
  const factory ProfileState.addressDeleteSuccess() =
      ProfileAddressDeleteSuccess;
  const factory ProfileState.addressDeleteError({required String message}) =
      ProfileAddressDeleteError;
}
