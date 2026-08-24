import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/profile/data/models/change_password_request_body_model.dart';
import 'package:labees/features/profile/data/models/change_password_response_model.dart';
import 'package:labees/features/profile/domain/repos/profile_repo.dart';

class ChangePasswordUsecase {
  final ProfileRepo profileRepo;

  ChangePasswordUsecase(this.profileRepo);

  Future<Either<ApiErrorHandler, ChangePasswordResponseModel>> call(
    ChangePasswordRequestBodyModel changePasswordRequestBody,
  ) {
    return profileRepo.changePassword(changePasswordRequestBody);
  }
}
