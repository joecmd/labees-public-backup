import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/home_sections/data/models/home_section_model.dart';
import 'package:labees_dashboard/features/home_sections/data/models/home_section_request_model.dart';
import 'package:retrofit/retrofit.dart';

part 'home_sections_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class HomeSectionsApiService {
  factory HomeSectionsApiService(Dio dio, {String baseUrl}) =
      _HomeSectionsApiService;

  @GET('/home-sections/admin')
  Future<HomeSectionsListResponse> getEntries({
    @Query('page') int page = 1,
    @Query('limit') int limit = 100,
  });

  @POST('/home-sections/admin')
  Future<void> createEntry(@Body() HomeSectionRequestModel body);

  @PUT('/home-sections/admin/{entryId}')
  Future<void> updateEntry(
    @Path('entryId') String entryId,
    @Body() HomeSectionRequestModel body,
  );

  @DELETE('/home-sections/admin/{entryId}')
  Future<void> deleteEntry(@Path('entryId') String entryId);

  @PATCH('/home-sections/admin/{entryId}/toggle')
  Future<void> toggleEntry(
    @Path('entryId') String entryId,
    @Body() Map<String, dynamic> body,
  );

  @PUT('/home-sections/admin/reorder')
  Future<void> reorderEntries(@Body() Map<String, dynamic> body);

  @GET('/brands')
  Future<HttpResponse<dynamic>> listBrands({
    @Query('search') String? search,
    @Query('limit') int limit = 50,
    @Query('localized') bool localized = true,
  });

  @GET('/products')
  Future<HttpResponse<dynamic>> listProducts({
    @Query('search') String? search,
    @Query('limit') int limit = 50,
    @Query('localized') bool localized = true,
  });
}
