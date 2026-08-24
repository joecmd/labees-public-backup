import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/profile/domain/repos/profile_repo.dart';
import 'package:labees/core/models/user_model.dart';

class GetProfileUsecase {
  final ProfileRepo _profileRepo;

  GetProfileUsecase(this._profileRepo);

  Future<Either<ApiErrorHandler, UserModel>> call() async {
    return await _profileRepo.getUserProfile();
  }
}
