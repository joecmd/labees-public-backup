import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/profile/data/apis/profile_api.dart';
import 'package:labees_dashboard/features/profile/data/models/address_model.dart';
import 'package:labees_dashboard/features/profile/data/models/change_password_request_model.dart';
import 'package:labees_dashboard/features/profile/data/models/create_address_request_model.dart';
import 'package:labees_dashboard/features/profile/data/models/profile_user_model.dart';
import 'package:labees_dashboard/features/profile/data/models/update_profile_request_model.dart';
import 'package:retrofit/retrofit.dart';

part 'profile_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class ProfileApiService {
  factory ProfileApiService(Dio dio, {String baseUrl}) = _ProfileApiService;

  @GET(ProfileApi.profile)
  Future<ProfileApiResponse> getProfile();

  @PUT(ProfileApi.profile)
  Future<ProfileApiResponse> updateProfile(
    @Body() UpdateProfileRequestModel body,
  );

  @POST(ProfileApi.changePassword)
  Future<ChangePasswordApiResponse> changePassword(
    @Body() ChangePasswordRequestModel body,
  );

  @GET(ProfileApi.addresses)
  Future<AddressesListApiResponse> getAddresses();

  @POST(ProfileApi.addresses)
  Future<AddressApiResponse> createAddress(
    @Body() CreateAddressRequestModel body,
  );

  @PUT(ProfileApi.addressById)
  Future<AddressApiResponse> updateAddress(
    @Path('addressId') String addressId,
    @Body() CreateAddressRequestModel body,
  );

  @DELETE(ProfileApi.addressById)
  Future<void> deleteAddress(
    @Path('addressId') String addressId,
  );
}
