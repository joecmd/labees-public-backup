import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/features/admin/data/repos/admin_dashboard_repo_impl.dart';
import 'package:labees_dashboard/features/admin/presentation/cubits/admin_dashboard_state.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class AdminDashboardCubit extends Cubit<AdminDashboardState> {
  final AdminDashboardRepoImpl _repo;

  AdminDashboardCubit(this._repo) : super(const AdminDashboardState.initial());

  Future<void> fetchStats(DashboardPeriod period, {String? month}) async {
    emit(const AdminDashboardState.dashboardStatsLoading());
    final result = await _repo.fetchStats(period, month: month);
    result.fold(
      (error) => emit(
        AdminDashboardState.dashboardStatsError(
          message: error.apiErrorModel.errorMessage ?? 'Failed to load stats.',
        ),
      ),
      (data) => emit(AdminDashboardState.dashboardStatsSuccess(data)),
    );
  }

  Future<void> fetchSalesChart(DashboardPeriod period) async {
    emit(const AdminDashboardState.salesChartLoading());
    final result = await _repo.fetchSalesChart(period);
    result.fold(
      (error) => emit(
        AdminDashboardState.salesChartError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to load chart.',
        ),
      ),
      (data) => emit(AdminDashboardState.salesChartSuccess(data)),
    );
  }
}
