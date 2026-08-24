import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/auth/data/models/login_request_model.dart';
import 'package:labees_dashboard/features/auth/data/models/login_response_model.dart';
import 'package:retrofit/retrofit.dart';

import 'auth_api.dart';

part 'auth_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class AuthApiService {
  factory AuthApiService(Dio dio, {String baseUrl}) = _AuthApiService;

  @POST(AuthApi.login)
  Future<LoginApiResponse> login(@Body() LoginRequestModel body);

  @POST('/auth/forget-password')
  Future<dynamic> forgetPassword(@Body() Map<String, dynamic> body);

  @POST('/auth/verify-otp')
  Future<dynamic> verifyOtp(@Body() Map<String, dynamic> body);

  @POST('/auth/reset-password')
  Future<dynamic> resetPassword(@Body() Map<String, dynamic> body);
}
