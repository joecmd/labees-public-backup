import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/forget_password/domain/repos/forget_password_repo.dart';

class SubmitCodeUsecase {
  final ForgetPasswordRepo forgetPasswordRepo;

  SubmitCodeUsecase(this.forgetPasswordRepo);

  Future<Either<ApiErrorHandler, String>> call(
    String phoneNumber,
    String code,
  ) {
    return forgetPasswordRepo.submitCode(phoneNumber, code);
  }
}
