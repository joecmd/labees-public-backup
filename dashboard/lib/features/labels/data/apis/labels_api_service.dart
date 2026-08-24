import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/labels/data/models/label_model.dart';
import 'package:labees_dashboard/features/labels/data/models/label_request_model.dart';

part 'labels_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class LabelsApiService {
  factory LabelsApiService(Dio dio, {String baseUrl}) = _LabelsApiService;

  @GET('/labels/mine')
  Future<LabelsListResponse> getMine();

  @POST('/labels')
  Future<void> createLabel(@Body() LabelRequestModel body);

  @PUT('/labels/{labelId}')
  Future<void> updateLabel(
    @Path('labelId') String labelId,
    @Body() LabelRequestModel body,
  );

  @DELETE('/labels/{labelId}')
  Future<void> deleteLabel(@Path('labelId') String labelId);
}
