import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/users/data/apis/vendor_detail_api.dart';
import 'package:labees_dashboard/features/users/data/models/brand_owner_detail_model.dart';
import 'package:labees_dashboard/features/users/data/models/brand_owner_stats_model.dart';
import 'package:labees_dashboard/features/users/data/models/update_brand_owner_request_model.dart';
import 'package:labees_dashboard/features/users/data/models/vendor_product_model.dart';
import 'package:labees_dashboard/features/users/data/models/vendor_revenue_chart_model.dart';
import 'package:retrofit/retrofit.dart';

part 'vendor_detail_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class VendorDetailApiService {
  factory VendorDetailApiService(Dio dio, {String baseUrl}) =
      _VendorDetailApiService;

  @GET(VendorDetailApi.brandOwnerDetail)
  Future<BrandOwnerDetailApiResponse> getBrandOwnerDetail(
    @Path('id') String id,
  );

  @GET(VendorDetailApi.brandOwnerStats)
  Future<BrandOwnerStatsApiResponse> getBrandOwnerStats(
    @Path('id') String id, {
    @Query('period') required String period,
  });

  @GET(VendorDetailApi.brandOwnerRevenue)
  Future<VendorRevenueChartApiResponse> getBrandOwnerRevenue(
    @Path('id') String id, {
    @Query('period') required String period,
  });

  @GET(VendorDetailApi.brandProducts)
  Future<VendorProductsListApiResponse> getBrandProducts(
    @Path('brandId') String brandId, {
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('search') String? search,
  });

  @PUT(VendorDetailApi.updateBrandOwner)
  Future<void> updateBrandOwner(
    @Path('id') String id,
    @Body() UpdateBrandOwnerRequestModel body,
  );

  @DELETE(VendorDetailApi.deleteBrandOwner)
  Future<void> deleteBrandOwner(@Path('id') String id);

  @PATCH(VendorDetailApi.couponsEnabled)
  Future<void> setCouponsEnabled(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );
}
