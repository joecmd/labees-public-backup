import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/store/data/apis/store_api.dart';
import 'package:labees_dashboard/features/store/data/models/brand_category_model.dart';
import 'package:labees_dashboard/features/store/data/models/brand_payout_details_model.dart';
import 'package:labees_dashboard/features/store/data/models/update_brand_request_model.dart';
import 'package:labees_dashboard/features/vendor/data/models/brand_model.dart';
import 'package:retrofit/retrofit.dart';

part 'store_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class StoreApiService {
  factory StoreApiService(Dio dio, {String baseUrl}) = _StoreApiService;

  @GET(StoreApi.brandCategories)
  Future<BrandCategoriesApiResponse> getBrandCategories(
    @Path('brandId') String brandId,
  );

  @PUT(StoreApi.brandById)
  Future<UpdateBrandApiResponse> updateBrand(
    @Path('brandId') String brandId,
    @Body() UpdateBrandRequestModel body,
  );

  @GET(StoreApi.payoutDetails)
  Future<BrandPayoutDetailsApiResponse> getPayoutDetails();

  @PUT(StoreApi.payoutDetails)
  Future<BrandPayoutDetailsApiResponse> updatePayoutDetails(
    @Body() Map<String, dynamic> body,
  );

  @GET(StoreApi.brandById)
  Future<GetMyBrandApiResponse> getBrand(
    @Path('brandId') String brandId, {
    @Query('localized') bool? localized,
  });
}
