import 'package:dio/dio.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:labees/features/login/data/apis/login_api_constants.dart';
import 'package:labees/features/login/data/models/login_request_body_model.dart';
import 'package:labees/features/login/data/models/login_response_model.dart';
import 'package:retrofit/retrofit.dart';

part 'login_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class LoginApiService {
  factory LoginApiService(Dio dio, {String baseUrl}) = _LoginApiService;

  @POST(LoginApiConstants.login)
  Future<LoginResponseModel> login(
    @Body() LoginRequestBodyModel loginRequestBody,
  );

  @POST(LoginApiConstants.phoneLogin)
  Future<LoginResponseModel> phoneLogin(@Body() Map<String, dynamic> body);

  @POST(LoginApiConstants.google)
  Future<LoginResponseModel> googleLogin(@Body() Map<String, dynamic> body);
}
