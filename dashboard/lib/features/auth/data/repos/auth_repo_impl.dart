import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/auth/data/apis/auth_api_service.dart';
import 'package:labees_dashboard/features/auth/data/models/login_request_model.dart';
import 'package:labees_dashboard/features/auth/data/models/login_response_model.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class AuthRepoImpl {
  final AuthApiService _service;

  AuthRepoImpl(this._service);

  Future<Either<ApiErrorHandler, LoginResponseModel>> login({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _service.login(
        LoginRequestModel(email: email, password: password),
      );
      return Right(result.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> requestPasswordReset(
    String phoneNumber,
  ) async {
    try {
      await _service.forgetPassword({'phoneNumber': phoneNumber});
      return const Right(unit);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, String>> verifyPasswordResetCode({
    required String phoneNumber,
    required String code,
  }) async {
    try {
      final response = Map<String, dynamic>.from(
        await _service.verifyOtp({'phoneNumber': phoneNumber, 'otp': code})
            as Map,
      );
      final data = Map<String, dynamic>.from(response['data'] as Map);
      return Right(data['resetToken'] as String);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    try {
      await _service.resetPassword({
        'resetToken': resetToken,
        'newPassword': newPassword,
        'confirmPassword': newPassword,
      });
      return const Right(unit);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }
}
