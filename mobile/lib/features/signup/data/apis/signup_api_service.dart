import 'package:dio/dio.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:labees/features/signup/data/apis/signup_api_constants.dart';
import 'package:labees/features/signup/data/models/signup_request_body_model.dart';
import 'package:labees/features/signup/data/models/signup_response_model.dart';
import 'package:retrofit/retrofit.dart';

part 'signup_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class SignupApiService {
  factory SignupApiService(Dio dio, {String baseUrl}) = _SignupApiService;

  @POST(SignupApiConstants.signUp)
  Future<SignupResponseModel> signUp(
    @Body() SignupRequestBodyModel signupRequestBody,
  );
}
