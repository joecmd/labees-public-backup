import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/forget_password/domain/repos/forget_password_repo.dart';

class ResendCodeUseCase {
  final ForgetPasswordRepo forgetPasswordRepo;

  ResendCodeUseCase(this.forgetPasswordRepo);

  Future<Either<ApiErrorHandler, bool>> call(String phoneNumber) async {
    return await forgetPasswordRepo.resendCode(phoneNumber);
  }
}