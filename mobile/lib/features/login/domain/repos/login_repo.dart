import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/login/data/models/login_request_body_model.dart';
import 'package:labees/features/profile/domain/entities/user_entity.dart';

abstract class LoginRepo {
  Future<Either<ApiErrorHandler, UserEntity>> login(
    LoginRequestBodyModel loginRequestBody,
  );

  Future<Either<ApiErrorHandler, UserEntity>> loginWithPhone({
    required String phoneNumber,
    required String firebaseIdToken,
  });

  Future<Either<ApiErrorHandler, UserEntity>> loginWithGoogle(String idToken);
}
