import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/users/data/apis/admin_detail_api.dart';
import 'package:labees_dashboard/features/users/data/models/admin_detail_model.dart';
import 'package:labees_dashboard/features/users/data/models/update_admin_request_model.dart';
import 'package:retrofit/retrofit.dart';

part 'admin_detail_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class AdminDetailApiService {
  factory AdminDetailApiService(Dio dio, {String? baseUrl}) =
      _AdminDetailApiService;

  @GET(AdminDetailApi.adminDetail)
  Future<AdminDetailApiResponse> getAdminDetail(@Path('userId') String userId);

  @PUT(AdminDetailApi.updateAdmin)
  Future<void> updateAdmin(
    @Path('userId') String userId,
    @Body() UpdateAdminRequestModel body,
  );
}
