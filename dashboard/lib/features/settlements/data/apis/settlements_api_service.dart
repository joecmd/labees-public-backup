import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/settlements/data/models/settlement_model.dart';
import 'package:retrofit/retrofit.dart';

part 'settlements_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class SettlementsApiService {
  factory SettlementsApiService(Dio dio, {String baseUrl}) =
      _SettlementsApiService;

  @GET('/admin/settlements')
  Future<SettlementsResponse> list(@Query('month') String month);

  @PATCH('/admin/settlements/brands/{brandId}/bank')
  Future<void> updateBank(
    @Path('brandId') String brandId,
    @Body() Map<String, dynamic> body,
  );

  @PATCH('/admin/settlements/brands/{brandId}/commission')
  Future<void> updateCommission(
    @Path('brandId') String brandId,
    @Body() Map<String, dynamic> body,
  );

  @POST('/admin/settlements/brands/{brandId}/pay')
  Future<void> markPaid(
    @Path('brandId') String brandId,
    @Body() Map<String, dynamic> body,
  );
}
