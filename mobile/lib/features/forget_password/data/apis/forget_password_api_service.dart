import 'package:dio/dio.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:retrofit/retrofit.dart';

part 'forget_password_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class ForgetPasswordApiService {
  factory ForgetPasswordApiService(Dio dio, {String baseUrl}) =
      _ForgetPasswordApiService;

  @POST('/auth/forget-password')
  Future<dynamic> forgotPassword(@Body() Map<String, dynamic> request);

  @POST('/auth/verify-otp')
  Future<dynamic> verifyOtp(@Body() Map<String, dynamic> request);

  @POST('/auth/reset-password')
  Future<dynamic> resetPassword(@Body() Map<String, dynamic> request);
}
