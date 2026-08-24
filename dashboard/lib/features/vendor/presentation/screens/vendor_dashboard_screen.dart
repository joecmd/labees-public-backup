import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/dashboard_stat_card.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/core/widgets/month_picker.dart';
import 'package:labees_dashboard/core/widgets/sales_performance_chart.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/login_screen.dart';
import 'package:labees_dashboard/features/vendor/data/models/vendor_stats_model.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_state.dart';
import 'package:labees_dashboard/features/vendor/presentation/cubits/vendor_dashboard_cubit.dart';
import 'package:labees_dashboard/features/vendor/presentation/cubits/vendor_dashboard_state.dart';

class VendorDashboardScreen extends StatelessWidget {
  const VendorDashboardScreen({super.key});

  static const String routePath = '/vendor/dashboard';

  @override
  Widget build(BuildContext context) {
    return BlocProvider<VendorDashboardCubit>(
      create: (_) => GetIt.instance<VendorDashboardCubit>(),
      child: const _VendorDashboardView(),
    );
  }
}

class _VendorDashboardView extends StatefulWidget {
  const _VendorDashboardView();

  @override
  State<_VendorDashboardView> createState() => _VendorDashboardViewState();
}

class _VendorDashboardViewState extends State<_VendorDashboardView> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileCubit>().fetchProfile();
    context.read<VendorDashboardCubit>().initVendorDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(LoginScreen.routePath);
      },
      child: Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: BlocBuilder<VendorDashboardCubit, VendorDashboardState>(
          buildWhen: (prev, curr) =>
              curr is VendorBrandInitLoading ||
              curr is VendorBrandInitSuccess ||
              curr is VendorBrandInitError,
          builder: (context, state) {
            return state.maybeWhen(
              brandInitLoading: () => const Center(
                child: CircularProgressIndicator(
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
              brandInitError: (message) => Center(
                child: ErrorRetryWidget(
                  message: message,
                  onRetry: () => context
                      .read<VendorDashboardCubit>()
                      .initVendorDashboard(),
                ),
              ),
              orElse: () => const _DashboardContent(),
            );
          },
        ),
      ),
    );
  }
}

class _DashboardContent extends StatefulWidget {
  const _DashboardContent();

  @override
  State<_DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<_DashboardContent> {
  // Selected month for the stat cards (YYYY-MM); null = current month.
  String? _selectedMonth;

  void _onMonthChanged(String? month) {
    setState(() => _selectedMonth = month);
    // Cards only — chart stays a 12-month trend.
    context.read<VendorDashboardCubit>().loadStats(month: month);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 30.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ────────────────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      BlocBuilder<ProfileCubit, ProfileState>(
                        buildWhen: (_, c) =>
                            c is ProfileFetchLoading ||
                            c is ProfileFetchSuccess ||
                            c is ProfileFetchError,
                        builder: (context, state) => Text(
                          state.maybeWhen(
                            profileSuccess: (profile) => 'dashboard.greeting'
                                .tr(namedArgs: {'name': profile.fullName}),
                            orElse: () => 'dashboard.greeting'.tr(
                              namedArgs: {'name': 'dashboard.role_vendor'.tr()},
                            ),
                          ),
                          style: TextStyle(
                            fontFamily: FontFamilyHelper.changa,
                            fontSize: 30.sp,
                            fontWeight: FontWeightHelper.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      Gap(8.w),
                      Text('👋', style: TextStyle(fontSize: 26.sp)),
                    ],
                  ),
                  Text(
                    "Welcome back! Here's your performance overview.",
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 18.sp,
                      fontWeight: FontWeightHelper.bold,
                      color: AppColors.greyBlueColor,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              MonthPicker(
                selectedMonth: _selectedMonth,
                onChanged: _onMonthChanged,
              ),
              SizedBox(width: 12.w),
              InkWell(
                onTap: () =>
                    context.read<VendorDashboardCubit>().initVendorDashboard(),
                child: Container(
                  width: 37.w,
                  height: 46.h,
                  decoration: BoxDecoration(
                    color: AppColors.mainDarkBlueColor,
                    borderRadius: BorderRadius.circular(6.r),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x40000000),
                        blurRadius: 20,
                        spreadRadius: 2,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.refresh_rounded,
                    color: Colors.white,
                    size: 20.sp,
                  ),
                ),
              ),
            ],
          ),
          Gap(28.h),

          // ── Stat cards ────────────────────────────────────────────────
          BlocBuilder<VendorDashboardCubit, VendorDashboardState>(
            buildWhen: (prev, curr) =>
                curr is VendorStatsLoading ||
                curr is VendorStatsSuccess ||
                curr is VendorStatsError,
            builder: (context, state) {
              return state.maybeWhen(
                statsLoading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                statsError: (message) => ErrorRetryWidget(
                  message: message,
                  onRetry: () =>
                      context.read<VendorDashboardCubit>().loadStats(),
                ),
                statsSuccess: (stats) => _StatsRow(stats: stats),
                orElse: () => const _StatsRow(stats: null),
              );
            },
          ),
          Gap(28.h),

          // ── "Sales Performance" title ─────────────────────────────────
          Text(
            'Sales Performance',
            style: TextStyle(
              fontFamily: FontFamilyHelper.changa,
              fontSize: 25.sp,
              fontWeight: FontWeightHelper.bold,
              color: AppColors.mainDarkBlueColor,
            ),
          ),
          Gap(14.h),

          // ── Chart ─────────────────────────────────────────────────────
          BlocBuilder<VendorDashboardCubit, VendorDashboardState>(
            buildWhen: (prev, curr) =>
                curr is VendorChartLoading ||
                curr is VendorChartSuccess ||
                curr is VendorChartError,
            builder: (context, state) {
              return state.maybeWhen(
                chartLoading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                chartError: (message) => ErrorRetryWidget(
                  message: message,
                  onRetry: () =>
                      context.read<VendorDashboardCubit>().loadChart(),
                ),
                chartSuccess: (chart) => SalesPerformanceChart(
                  salesSpots: chart.data
                      ?.asMap()
                      .entries
                      .map((e) =>
                          FlSpot(e.key.toDouble(), e.value.sales ?? 0.0))
                      .toList(),
                  orderSpots: chart.data
                      ?.asMap()
                      .entries
                      .map((e) => FlSpot(
                            e.key.toDouble(),
                            (e.value.orderCount ?? 0).toDouble(),
                          ))
                      .toList(),
                  xLabels: chart.data
                      ?.map((p) => _toMonthLabel(p.date ?? ''))
                      .toList(),
                ),
                orElse: () => const SalesPerformanceChart(),
              );
            },
          ),
        ],
      ),
    );
  }

  static String _toMonthLabel(String date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final parts = date.split('-');
    if (parts.length >= 2) {
      final month = int.tryParse(parts[1]);
      if (month != null && month >= 1 && month <= 12) {
        return months[month - 1];
      }
    }
    return date.length >= 3 ? date.substring(0, 3) : date;
  }

}

class _StatsRow extends StatelessWidget {
  final VendorStatsData? stats;

  const _StatsRow({required this.stats});

  @override
  Widget build(BuildContext context) {
    // Fee as a whole-number percent for the card label (rate is fractional).
    final feePct = stats?.commissionRate != null
        ? (stats!.commissionRate! * 100).toStringAsFixed(0)
        : null;
    return Column(
      children: [
        Row(
          children: [
            DashboardStatCard(
              icon: Icons.grid_view_rounded,
              label: 'Total Sales',
              value: stats?.totalSales?.toString() ?? '—',
            ),
            SizedBox(width: 16.w),
            DashboardStatCard(
              icon: Icons.inventory_2_outlined,
              label: 'Total Orders',
              value: stats?.totalOrders?.toString() ?? '—',
            ),
            SizedBox(width: 16.w),
            DashboardStatCard(
              icon: Icons.attach_money_rounded,
              label: 'Total Revenue',
              value: stats?.totalRevenue != null
                  ? 'QAR ${stats!.totalRevenue!.toStringAsFixed(0)}'
                  : '—',
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            DashboardStatCard(
              icon: Icons.percent_rounded,
              label: feePct != null ? 'Platform Fee ($feePct%)' : 'Platform Fee',
              value: stats?.platformFee != null
                  ? 'QAR ${stats!.platformFee!.toStringAsFixed(0)}'
                  : '—',
            ),
            SizedBox(width: 16.w),
            DashboardStatCard(
              icon: Icons.account_balance_wallet_outlined,
              label: 'Your Payout',
              value: stats?.payout != null
                  ? 'QAR ${stats!.payout!.toStringAsFixed(0)}'
                  : '—',
            ),
            SizedBox(width: 16.w),
            // Spacer card slot to keep the two rows aligned (3 columns each).
            const Expanded(child: SizedBox()),
          ],
        ),
      ],
    );
  }
}
