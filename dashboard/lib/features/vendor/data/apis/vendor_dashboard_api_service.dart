import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/vendor/data/apis/vendor_dashboard_api.dart';
import 'package:labees_dashboard/features/vendor/data/models/brand_model.dart';
import 'package:labees_dashboard/features/vendor/data/models/sales_chart_model.dart';
import 'package:labees_dashboard/features/vendor/data/models/vendor_stats_model.dart';
import 'package:retrofit/retrofit.dart';

part 'vendor_dashboard_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class VendorDashboardApiService {
  factory VendorDashboardApiService(Dio dio, {String baseUrl}) =
      _VendorDashboardApiService;

  @GET(VendorDashboardApi.vendorDashboardStats)
  Future<VendorStatsApiResponse> getStats({
    @Query('period') String? period,
    @Query('month') String? month,
  });

  @GET(VendorDashboardApi.vendorDashboardSalesChart)
  Future<SalesChartApiResponse> getSalesChart({
    @Query('period') String? period,
  });

  @GET(VendorDashboardApi.getMyBrand)
  Future<GetMyBrandApiResponse> getMyBrand({
    // Request-scoped override of the global `localized: true` default so the
    // store profile gets the full bilingual name/description for editing.
    @Query('localized') bool? localized,
  });
}
