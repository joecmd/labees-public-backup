import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';

abstract class ForgetPasswordRepo {
  Future<Either<ApiErrorHandler, bool>> submitPhoneNumber(String phoneNumber);
  Future<Either<ApiErrorHandler, String>> submitCode(
    String phoneNumber,
    String code,
  );
  Future<Either<ApiErrorHandler, bool>> resendCode(String phoneNumber);
  Future<Either<ApiErrorHandler, bool>> resetPassword(
    String resetToken,
    String newPassword,
  );
}
