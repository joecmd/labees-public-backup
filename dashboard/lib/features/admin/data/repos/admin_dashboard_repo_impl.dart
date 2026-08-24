import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/admin/data/apis/admin_api_service.dart';
import 'package:labees_dashboard/features/admin/data/models/admin_dashboard_stats_model.dart';
import 'package:labees_dashboard/features/admin/data/models/sales_chart_model.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class AdminDashboardRepoImpl {
  final AdminApiService _service;

  AdminDashboardRepoImpl(this._service);

  Future<Either<ApiErrorHandler, AdminDashboardStatsModel>> fetchStats(
    DashboardPeriod period, {
    String? month,
  }) async {
    try {
      final result = await _service.fetchStats(period.name, month: month);
      return Right(result.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, SalesChartResponseModel>> fetchSalesChart(
    DashboardPeriod period,
  ) async {
    try {
      final result = await _service.fetchSalesChart(period.name);
      return Right(result.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
