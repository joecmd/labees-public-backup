import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/dashboard_stat_card.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/core/widgets/sales_performance_chart.dart';
import 'package:labees_dashboard/features/admin/data/models/sales_chart_model.dart';
import 'package:labees_dashboard/features/admin/presentation/cubits/admin_dashboard_cubit.dart';
import 'package:labees_dashboard/features/admin/presentation/cubits/admin_dashboard_state.dart';
import 'package:labees_dashboard/features/admin/presentation/widgets/vendor_commission_table.dart';
import 'package:labees_dashboard/core/widgets/month_picker.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/login_screen.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_state.dart';
import 'package:go_router/go_router.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  static const String routePath = '/admin/dashboard';

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  // Selected month for the stat cards (YYYY-MM); null = current month.
  String? _selectedMonth;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProfileCubit>().fetchProfile();
      context.read<AdminDashboardCubit>().fetchStats(
        DashboardPeriod.monthly,
        month: _selectedMonth,
      );
      context.read<AdminDashboardCubit>().fetchSalesChart(
        DashboardPeriod.monthly,
      );
    });
  }

  void _onMonthChanged(String? month) {
    setState(() => _selectedMonth = month);
    // Cards only — the chart stays a 12-month trend.
    context.read<AdminDashboardCubit>().fetchStats(
      DashboardPeriod.monthly,
      month: month,
    );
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
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 30.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ───────────────────────────────────────────────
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
                                profileSuccess: (profile) =>
                                    'Hello, ${profile.fullName}',
                                orElse: () => 'Hello, Admin',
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
                        "Welcome back! Here's the system overview.",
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
                    onTap: () {
                      context.read<AdminDashboardCubit>().fetchStats(
                        DashboardPeriod.monthly,
                        month: _selectedMonth,
                      );
                      context.read<AdminDashboardCubit>().fetchSalesChart(
                        DashboardPeriod.monthly,
                      );
                    },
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

              // ── Stat cards ──────────────────────────────────────────
              BlocBuilder<AdminDashboardCubit, AdminDashboardState>(
                buildWhen: (_, c) =>
                    c is AdminDashboardStatsLoading ||
                    c is AdminDashboardStatsSuccess ||
                    c is AdminDashboardStatsError,
                builder: (context, state) => state.maybeWhen(
                  dashboardStatsLoading: () => SizedBox(
                    height: 90.h,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                  ),
                  dashboardStatsSuccess: (stats) => Column(
                    children: [
                      Row(
                        children: [
                          DashboardStatCard(
                            icon: Icons.people_alt_outlined,
                            label: 'Total Users',
                            value: stats.totalUsers.toString(),
                          ),
                          SizedBox(width: 16.w),
                          DashboardStatCard(
                            icon: Icons.storefront_outlined,
                            label: 'Active Vendors',
                            value: stats.activeVendors.toString(),
                          ),
                          SizedBox(width: 16.w),
                          DashboardStatCard(
                            icon: Icons.shopping_cart_outlined,
                            label: 'Total Orders',
                            value: stats.totalOrders.toString(),
                          ),
                          SizedBox(width: 16.w),
                          DashboardStatCard(
                            icon: Icons.attach_money_rounded,
                            label: 'Total Revenue',
                            value: 'QAR ${stats.totalRevenue.toStringAsFixed(0)}',
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      Row(
                        children: [
                          DashboardStatCard(
                            icon: Icons.account_balance_rounded,
                            label: 'Platform Profit',
                            value:
                                'QAR ${stats.totalPlatformProfit.toStringAsFixed(0)}',
                          ),
                          SizedBox(width: 16.w),
                          DashboardStatCard(
                            icon: Icons.payments_outlined,
                            label: 'Owed to Vendors',
                            value:
                                'QAR ${stats.totalOwedToVendors.toStringAsFixed(0)}',
                          ),
                          SizedBox(width: 16.w),
                          DashboardStatCard(
                            icon: Icons.local_shipping_outlined,
                            label: 'Shipping Collected',
                            value:
                                'QAR ${stats.totalShipping.toStringAsFixed(0)}',
                          ),
                          SizedBox(width: 16.w),
                          const Expanded(child: SizedBox()),
                        ],
                      ),
                    ],
                  ),
                  dashboardStatsError: (msg) => SizedBox(
                    height: 90.h,
                    child: ErrorRetryWidget(
                      message: msg,
                      onRetry: () => context
                          .read<AdminDashboardCubit>()
                          .fetchStats(DashboardPeriod.monthly),
                    ),
                  ),
                  orElse: () => const SizedBox.shrink(),
                ),
              ),
              Gap(28.h),

              // ── "Sales Performance" title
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

              // ── Chart ───────────────────────────────────────────────
              BlocBuilder<AdminDashboardCubit, AdminDashboardState>(
                buildWhen: (_, c) =>
                    c is AdminSalesChartLoading ||
                    c is AdminSalesChartSuccess ||
                    c is AdminSalesChartError,
                builder: (context, state) => state.maybeWhen(
                  salesChartLoading: () => SizedBox(
                    height: 500.h,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                  ),
                  salesChartSuccess: (chart) => SalesPerformanceChart(
                    salesSpots: chart.data
                        .asMap()
                        .entries
                        .map((e) => FlSpot(e.key.toDouble(), e.value.sales))
                        .toList(),
                    orderSpots: chart.data
                        .asMap()
                        .entries
                        .map((e) => FlSpot(
                              e.key.toDouble(),
                              e.value.orderCount.toDouble(),
                            ))
                        .toList(),
                    xLabels: chart.data.map(_monthLabel).toList(),
                  ),
                  salesChartError: (msg) => SizedBox(
                    height: 500.h,
                    child: ErrorRetryWidget(
                      message: msg,
                      onRetry: () => context
                          .read<AdminDashboardCubit>()
                          .fetchSalesChart(DashboardPeriod.monthly),
                    ),
                  ),
                  orElse: () => const SalesPerformanceChart(),
                ),
              ),

              Gap(28.h),

              // ── Per-vendor commission breakdown ─────────────────────
              BlocBuilder<AdminDashboardCubit, AdminDashboardState>(
                buildWhen: (_, c) =>
                    c is AdminDashboardStatsLoading ||
                    c is AdminDashboardStatsSuccess ||
                    c is AdminDashboardStatsError,
                builder: (context, state) => state.maybeWhen(
                  dashboardStatsSuccess: (stats) => stats
                          .vendorBreakdown.isEmpty
                      ? const SizedBox.shrink()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Vendor Commission Breakdown',
                              style: TextStyle(
                                fontFamily: FontFamilyHelper.changa,
                                fontSize: 25.sp,
                                fontWeight: FontWeightHelper.bold,
                                color: AppColors.mainDarkBlueColor,
                              ),
                            ),
                            Gap(14.h),
                            VendorCommissionTable(
                              rows: stats.vendorBreakdown,
                            ),
                          ],
                        ),
                  orElse: () => const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Extracts a short month label from an ISO date string like "2026-04-15".
  String _monthLabel(SalesChartPoint point) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final parts = point.date.split('-');
    if (parts.length >= 2) {
      final idx = (int.tryParse(parts[1]) ?? 1) - 1;
      return months[idx.clamp(0, 11)];
    }
    return point.date;
  }
}
