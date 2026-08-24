import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/login/data/models/login_request_body_model.dart';
import 'package:labees/features/profile/domain/entities/user_entity.dart';
import 'package:labees/features/login/domain/repos/login_repo.dart';

class LoginUsecase {
  final LoginRepo loginRepo;

  LoginUsecase(this.loginRepo);

  Future<Either<ApiErrorHandler, UserEntity>> call(
    LoginRequestBodyModel loginRequestBody,
  ) {
    return loginRepo.login(loginRequestBody);
  }

  Future<Either<ApiErrorHandler, UserEntity>> phone({
    required String phoneNumber,
    required String firebaseIdToken,
  }) {
    return loginRepo.loginWithPhone(
      phoneNumber: phoneNumber,
      firebaseIdToken: firebaseIdToken,
    );
  }

  Future<Either<ApiErrorHandler, UserEntity>> google(String idToken) {
    return loginRepo.loginWithGoogle(idToken);
  }
}
