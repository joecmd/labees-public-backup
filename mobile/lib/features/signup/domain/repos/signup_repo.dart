import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/profile/domain/entities/user_entity.dart';
import 'package:labees/features/signup/data/models/signup_request_body_model.dart';

abstract class SignupRepo {
  Future<Either<ApiErrorHandler, UserEntity>> signup(
    SignupRequestBodyModel signupRequestBody,
  );
}
