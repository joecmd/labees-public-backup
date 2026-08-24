import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/forget_password/domain/repos/forget_password_repo.dart';
import 'package:labees/features/forget_password/data/apis/forget_password_api_service.dart';

class ForgetPasswordRepoImpl implements ForgetPasswordRepo {
  ForgetPasswordRepoImpl(this._api);

  final ForgetPasswordApiService _api;

  @override
  Future<Either<ApiErrorHandler, bool>> submitPhoneNumber(
    String phoneNumber,
  ) async {
    try {
      await _api.forgotPassword({'phoneNumber': phoneNumber});
      return const Right(true);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<ApiErrorHandler, String>> submitCode(
    String phoneNumber,
    String code,
  ) async {
    try {
      final rawResponse = await _api.verifyOtp({
        'phoneNumber': phoneNumber,
        'otp': code,
      });
      final response = Map<String, dynamic>.from(rawResponse as Map);
      final data = response['data'] as Map<String, dynamic>?;
      final token = data?['resetToken'] as String?;
      if (token == null || token.isEmpty) {
        throw const FormatException('Reset token missing');
      }
      return Right(token);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<ApiErrorHandler, bool>> resendCode(String phoneNumber) =>
      submitPhoneNumber(phoneNumber);

  @override
  Future<Either<ApiErrorHandler, bool>> resetPassword(
    String resetToken,
    String newPassword,
  ) async {
    try {
      await _api.resetPassword({
        'resetToken': resetToken,
        'newPassword': newPassword,
        'confirmPassword': newPassword,
      });
      return const Right(true);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }
}
