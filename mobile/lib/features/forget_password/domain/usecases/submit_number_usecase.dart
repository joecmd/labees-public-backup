import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/forget_password/domain/repos/forget_password_repo.dart';

class SubmitNumberUsecase {
  final ForgetPasswordRepo forgetPasswordRepo;

  SubmitNumberUsecase(this.forgetPasswordRepo);

  Future<Either<ApiErrorHandler, bool>> call(String phoneNumber) {
    return forgetPasswordRepo.submitPhoneNumber(phoneNumber);
  }
}