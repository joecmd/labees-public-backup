import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/notifications/data/models/broadcast_request_model.dart';

part 'push_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class PushApiService {
  factory PushApiService(Dio dio, {String baseUrl}) = _PushApiService;

  @POST('/notifications/admin/broadcast')
  Future<void> broadcast(@Body() BroadcastRequestModel body);
}
