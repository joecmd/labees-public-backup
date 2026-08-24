import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/users/data/models/brand_owner_list_item_model.dart';
import 'package:labees_dashboard/features/users/data/models/create_user_request_model.dart';
import 'package:labees_dashboard/features/users/data/models/user_stats_model.dart';
import 'package:labees_dashboard/features/users/data/models/user_audit_model.dart';
import 'package:labees_dashboard/features/users/data/models/users_list_response_model.dart';
import 'package:retrofit/retrofit.dart';

import 'users_api.dart';

part 'users_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class UsersApiService {
  factory UsersApiService(Dio dio, {String baseUrl}) = _UsersApiService;

  @GET(UsersApi.users)
  Future<AdminUsersListApiResponse> getUsers({
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('search') String? search,
    @Query('role') String? role,
    @Query('sort') String? sort,
    @Query('order') String? order,
  });

  @GET(UsersApi.userStats)
  Future<UserStatsApiResponse> getUserStats(@Query('period') String period);

  @GET(UsersApi.brandOwners)
  Future<BrandOwnersListApiResponse> getBrandOwners({
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('search') String? search,
  });

  @POST(UsersApi.users)
  Future<CreateUserApiResponse> createUser(@Body() CreateUserRequestModel body);

  @PATCH(UsersApi.userSuspension)
  Future<void> setUserSuspension(
    @Path('userId') String userId,
    @Body() Map<String, dynamic> body,
  );

  @GET(UsersApi.userAudit)
  Future<UserAuditApiResponse> getUserAudit(@Path('userId') String userId);

  @PUT(UsersApi.userDetail)
  Future<void> updateUserRole(
    @Path('userId') String userId,
    @Body() Map<String, dynamic> body,
  );
}
