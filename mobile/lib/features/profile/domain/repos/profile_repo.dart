import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/profile/data/models/change_password_request_body_model.dart';
import 'package:labees/features/profile/data/models/change_password_response_model.dart';
import 'package:labees/features/profile/data/models/update_profile_request_body_model.dart';
import 'package:labees/core/models/user_model.dart';

abstract class ProfileRepo {
  Future<Either<ApiErrorHandler, String>> updateUserProfile(
    UpdateProfileRequestBodyModel updateProfileRequestBody,
  );
  Future<Either<ApiErrorHandler, UserModel>> getUserProfile();
  Future<Either<ApiErrorHandler, ChangePasswordResponseModel>> changePassword(
    ChangePasswordRequestBodyModel changePasswordRequestBody,
  );
}
