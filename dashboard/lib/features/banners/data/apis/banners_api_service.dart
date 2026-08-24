import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/banners/data/models/banner_model.dart';
import 'package:labees_dashboard/features/banners/data/models/banner_request_model.dart';

part 'banners_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class BannersApiService {
  factory BannersApiService(Dio dio, {String baseUrl}) = _BannersApiService;

  @GET('/banners/admin')
  Future<BannersListResponse> getBanners({
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  @POST('/banners/admin')
  Future<void> createBanner(@Body() BannerRequestModel body);

  @PUT('/banners/admin/{bannerId}')
  Future<void> updateBanner(
    @Path('bannerId') String bannerId,
    @Body() BannerRequestModel body,
  );

  @DELETE('/banners/admin/{bannerId}')
  Future<void> deleteBanner(@Path('bannerId') String bannerId);

  // ── Target-picker lookups ──────────────────────────────────────────────────
  // Public list endpoints reused to populate the banner "Tap target" dropdown.
  // Responses are read as raw JSON and normalized in the repo (each endpoint
  // wraps its list differently), so the picker doesn't depend on full models.

  @GET('/brands')
  Future<HttpResponse<dynamic>> listBrands({
    @Query('search') String? search,
    @Query('limit') int? limit,
    @Query('localized') bool localized = true,
  });

  @GET('/products')
  Future<HttpResponse<dynamic>> listProducts({
    @Query('search') String? search,
    @Query('limit') int? limit,
    @Query('localized') bool localized = true,
  });

  @GET('/categories')
  Future<HttpResponse<dynamic>> listCategories({
    @Query('limit') int? limit,
    @Query('localized') bool localized = true,
  });
}
