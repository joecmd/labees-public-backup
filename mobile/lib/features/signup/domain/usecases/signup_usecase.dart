import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/signup/data/models/signup_request_body_model.dart';
import 'package:labees/features/profile/domain/entities/user_entity.dart';
import 'package:labees/features/signup/domain/repos/signup_repo.dart';

class SignupUsecase {
  final SignupRepo _signupRepo;

  SignupUsecase(this._signupRepo);

  Future<Either<ApiErrorHandler, UserEntity>> call(
    SignupRequestBodyModel signupRequestBody,
  ) async {
    return _signupRepo.signup(signupRequestBody);
  }
}
