import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/profile/data/models/update_profile_request_body_model.dart';
import 'package:labees/features/profile/domain/repos/profile_repo.dart';

class UpdateProfileUsecase {
  final ProfileRepo profileRepo;

  UpdateProfileUsecase(this.profileRepo);

  Future<Either<ApiErrorHandler, String>> call(
    UpdateProfileRequestBodyModel updateProfileRequestBody,
  ) async {
    return await profileRepo.updateUserProfile(updateProfileRequestBody);
  }
}
