import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/features/admin/data/models/admin_dashboard_stats_model.dart';
import 'package:labees_dashboard/features/admin/data/models/sales_chart_model.dart';

part 'admin_dashboard_state.freezed.dart';

@freezed
sealed class AdminDashboardState with _$AdminDashboardState {
  const factory AdminDashboardState.initial() = _Initial;

  // --- Dashboard Stats states ---
  const factory AdminDashboardState.dashboardStatsLoading() =
      AdminDashboardStatsLoading;
  const factory AdminDashboardState.dashboardStatsSuccess(
    AdminDashboardStatsModel stats,
  ) = AdminDashboardStatsSuccess;
  const factory AdminDashboardState.dashboardStatsError({
    required String message,
  }) = AdminDashboardStatsError;

  // --- Sales Chart states ---
  const factory AdminDashboardState.salesChartLoading() = AdminSalesChartLoading;
  const factory AdminDashboardState.salesChartSuccess(
    SalesChartResponseModel chart,
  ) = AdminSalesChartSuccess;
  const factory AdminDashboardState.salesChartError({
    required String message,
  }) = AdminSalesChartError;
}
