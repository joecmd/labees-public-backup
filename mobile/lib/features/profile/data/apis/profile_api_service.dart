import 'package:dio/dio.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:labees/features/profile/data/apis/profile_api_constants.dart';
import 'package:labees/features/profile/data/models/change_password_request_body_model.dart';
import 'package:labees/features/profile/data/models/change_password_response_model.dart';
import 'package:labees/features/profile/data/models/update_profile_request_body_model.dart';
import 'package:labees/features/profile/data/models/update_profile_response_model.dart';
import 'package:labees/features/profile/data/models/get_profile_response_model.dart';
import 'package:retrofit/retrofit.dart';

part 'profile_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class ProfileApiService {
  factory ProfileApiService(Dio dio, {String baseUrl}) = _ProfileApiService;

  @PUT(ProfileApiConstants.updateProfileEndpoint)
  Future<UpdateProfileResponseModel> updateProfile(
    @Body() UpdateProfileRequestBodyModel request,
  );

  @GET(ProfileApiConstants.getProfileEndpoint)
  Future<GetProfileResponseModel> getProfile();

  @POST(ProfileApiConstants.changePasswordEndpoint)
  Future<ChangePasswordResponseModel> changePassword(
    @Body() ChangePasswordRequestBodyModel changePasswordRequestBody,
  );
}
