import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/features/vendor/data/models/sales_chart_model.dart';
import 'package:labees_dashboard/features/vendor/data/models/vendor_stats_model.dart';

part 'vendor_dashboard_state.freezed.dart';

@freezed
sealed class VendorDashboardState with _$VendorDashboardState {
  const factory VendorDashboardState.initial() = _Initial;

  // — Brand Init —
  const factory VendorDashboardState.brandInitLoading() = VendorBrandInitLoading;
  const factory VendorDashboardState.brandInitSuccess() = VendorBrandInitSuccess;
  const factory VendorDashboardState.brandInitError({
    required String message,
  }) = VendorBrandInitError;

  // — Stats —
  const factory VendorDashboardState.statsLoading() = VendorStatsLoading;
  const factory VendorDashboardState.statsSuccess(VendorStatsData stats) =
      VendorStatsSuccess;
  const factory VendorDashboardState.statsError({
    required String message,
  }) = VendorStatsError;

  // — Chart —
  const factory VendorDashboardState.chartLoading() = VendorChartLoading;
  const factory VendorDashboardState.chartSuccess(SalesChartData chart) =
      VendorChartSuccess;
  const factory VendorDashboardState.chartError({
    required String message,
  }) = VendorChartError;
}
