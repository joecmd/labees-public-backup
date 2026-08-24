import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/models/user_model.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/profile/data/apis/profile_api_service.dart';
import 'package:labees/features/profile/data/models/change_password_request_body_model.dart';
import 'package:labees/features/profile/data/models/change_password_response_model.dart';
import 'package:labees/features/profile/data/models/update_profile_request_body_model.dart';
import 'package:labees/features/profile/domain/repos/profile_repo.dart';

class ProfileRepoImpl implements ProfileRepo {
  final ProfileApiService profileApiService;

  ProfileRepoImpl(this.profileApiService);

  @override
  Future<Either<ApiErrorHandler, String>> updateUserProfile(
    UpdateProfileRequestBodyModel updateProfileRequestBody,
  ) async {
    try {
      final response = await profileApiService.updateProfile(
        updateProfileRequestBody,
      );
      await saveUpdatedUser(response.responseData?.userData ?? UserModel());
      return Right(response.message ?? "Profile updated successfully");
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<void> saveUpdatedUser(UserModel user) async {
    SharedPrefHelper.user = user.toUser();
    await SharedPrefHelper.setData(
      SharedPrefKeys.userDataModel,
      json.encode(user.toJson()),
    );
  }

  @override
  Future<Either<ApiErrorHandler, UserModel>> getUserProfile() async {
    try {
      final response = await profileApiService.getProfile();
      final user = response.responseData?.userData ?? UserModel();
      await saveUpdatedUser(user);
      return Right(user);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<Either<ApiErrorHandler, ChangePasswordResponseModel>> changePassword(
    ChangePasswordRequestBodyModel changePasswordRequestBody,
  ) async {
    try {
      final response = await profileApiService.changePassword(
        changePasswordRequestBody,
      );
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
