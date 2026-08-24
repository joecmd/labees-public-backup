import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/admin/data/apis/admin_api.dart';
import 'package:labees_dashboard/features/admin/data/models/admin_dashboard_stats_model.dart';
import 'package:labees_dashboard/features/admin/data/models/sales_chart_model.dart';
import 'package:labees_dashboard/features/users/data/models/brand_create_request_model.dart';
import 'package:labees_dashboard/features/users/data/models/vendor_create_request_model.dart';
import 'package:retrofit/retrofit.dart';

part 'admin_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class AdminApiService {
  factory AdminApiService(Dio dio, {String baseUrl}) = _AdminApiService;

  @GET(AdminApi.dashboardStats)
  Future<AdminDashboardStatsApiResponse> fetchStats(
    @Query('period') String period, {
    @Query('month') String? month,
  });

  @GET(AdminApi.salesChart)
  Future<SalesChartApiResponse> fetchSalesChart(
    @Query('period') String period,
  );

  @POST('/admin/brand-owners')
  Future<CreateBrandOwnerApiResponse> createBrandOwner(
    @Body() VendorCreateRequestModel body,
  );

  @POST('/brands')
  Future<dynamic> createBrand(@Body() BrandCreateRequestModel body);

  @DELETE('/products/{productId}')
  Future<void> deleteProduct(@Path('productId') String productId);
}
