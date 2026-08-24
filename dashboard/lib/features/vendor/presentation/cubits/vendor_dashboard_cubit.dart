import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees_dashboard/features/vendor/data/repos/vendor_dashboard_repo_impl.dart';
import 'package:labees_dashboard/features/vendor/data/services/brand_service.dart';
import 'package:labees_dashboard/features/vendor/presentation/cubits/vendor_dashboard_state.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class VendorDashboardCubit extends Cubit<VendorDashboardState> {
  final VendorDashboardRepoImpl _repo;
  final BrandService _brandService;

  VendorDashboardCubit(this._repo, this._brandService)
      : super(const VendorDashboardState.initial());

  Future<void> initVendorDashboard() async {
    emit(const VendorDashboardState.brandInitLoading());

    final result = await _brandService.init();

    result.fold(
      (error) => emit(
        VendorDashboardState.brandInitError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to load brand information.',
        ),
      ),
      (_) {
        emit(const VendorDashboardState.brandInitSuccess());
        unawaited(loadStats());
        unawaited(loadChart());
      },
    );
  }

  Future<void> loadStats({String period = 'monthly', String? month}) async {
    emit(const VendorDashboardState.statsLoading());

    final result = await _repo.getStats(period, month: month);

    result.fold(
      (error) => emit(
        VendorDashboardState.statsError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to load dashboard stats.',
        ),
      ),
      (stats) => emit(VendorDashboardState.statsSuccess(stats)),
    );
  }

  Future<void> loadChart({String period = 'monthly'}) async {
    emit(const VendorDashboardState.chartLoading());

    final result = await _repo.getSalesChart(period);

    result.fold(
      (error) => emit(
        VendorDashboardState.chartError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to load sales chart.',
        ),
      ),
      (chart) => emit(VendorDashboardState.chartSuccess(chart)),
    );
  }
}
