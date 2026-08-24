import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/vendor/data/apis/vendor_dashboard_api_service.dart';
import 'package:labees_dashboard/features/vendor/data/models/sales_chart_model.dart';
import 'package:labees_dashboard/features/vendor/data/models/vendor_stats_model.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class VendorDashboardRepoImpl {
  final VendorDashboardApiService _api;

  VendorDashboardRepoImpl(this._api);

  Future<Either<ApiErrorHandler, VendorStatsData>> getStats(
    String? period, {
    String? month,
  }) async {
    try {
      final response = await _api.getStats(period: period, month: month);
      return Right(response.data ?? const VendorStatsData());
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, SalesChartData>> getSalesChart(
    String? period,
  ) async {
    try {
      final response = await _api.getSalesChart(period: period);
      return Right(response.data ?? const SalesChartData());
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
