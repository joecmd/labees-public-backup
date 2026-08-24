import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';

class SalesPerformanceChart extends StatelessWidget {
  final List<FlSpot>? salesSpots;
  final List<FlSpot>? orderSpots;
  final List<String>? xLabels;

  const SalesPerformanceChart({
    super.key,
    this.salesSpots,
    this.orderSpots,
    this.xLabels,
  });

  static const List<FlSpot> _defaultSales = [
    FlSpot(0, 42),
    FlSpot(1, 72),
    FlSpot(2, 55),
    FlSpot(3, 68),
    FlSpot(4, 76),
    FlSpot(5, 58),
    FlSpot(6, 63),
    FlSpot(7, 88),
    FlSpot(8, 48),
    FlSpot(9, 18),
  ];

  static const List<FlSpot> _defaultOrders = [
    FlSpot(0, 18),
    FlSpot(1, 28),
    FlSpot(2, 35),
    FlSpot(3, 38),
    FlSpot(4, 44),
    FlSpot(5, 36),
    FlSpot(6, 40),
    FlSpot(7, 60),
    FlSpot(8, 72),
    FlSpot(9, 78),
  ];

  static const List<String> _defaultLabels = [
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
  ];

  double _maxOf(List<FlSpot> spots) {
    if (spots.isEmpty) return 0;
    return spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
  }

  /// Compact axis/tooltip number: 1.2k for thousands, rounded otherwise.
  String _axisLabel(double v) {
    if (v.abs() >= 1000) {
      final k = v / 1000;
      return '${k.toStringAsFixed(k.truncateToDouble() == k ? 0 : 1)}k';
    }
    return v.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSales = salesSpots ?? _defaultSales;
    final effectiveOrders = orderSpots ?? _defaultOrders;
    final effectiveLabels = xLabels ?? _defaultLabels;
    final maxX = (effectiveSales.length - 1).toDouble().clamp(
      1.0,
      double.infinity,
    );

    // Revenue and order-count live on very different magnitudes. We plot both in
    // one window by scaling the order line onto the revenue (left) axis, then show
    // a second right axis (and tooltips) that report the *real* order counts.
    final maxSales = _maxOf(effectiveSales);
    final maxOrders = _maxOf(effectiveOrders);
    // Scale factor that maps an order-count value onto the revenue (left) axis,
    // so both lines share one window. The right axis divides by it again to
    // display the *real* order counts; tooltips do the same.
    final orderScale = (maxOrders > 0 && maxSales > 0)
        ? maxSales / maxOrders
        : 1.0;
    final scaledOrders = effectiveOrders
        .map((s) => FlSpot(s.x, s.y * orderScale))
        .toList();

    final maxY = maxSales > 0
        ? (maxSales * 1.2).clamp(1.0, double.infinity)
        : 100.0;
    final horizontalInterval = (maxY / 4).clamp(1.0, double.infinity);

    return Container(
      width: double.infinity,
      height: 500.h,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 20,
            spreadRadius: 2,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Chart header ─────────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sales Performance',
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 18.sp,
                      fontWeight: FontWeightHelper.bold,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                  Gap(2.h),
                  Text(
                    'Sales Revenue vs Order Count',
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 16.sp,
                      fontWeight: FontWeightHelper.medium,
                      color: AppColors.greyBlueColor,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              _LegendDot(
                color: AppColors.mainDarkBlueColor,
                label: 'Sales Revenue',
                labelColor: AppColors.mainDarkBlueColor,
              ),
              Gap(18.w),
              _LegendDot(
                color: AppColors.greyBlueColor,
                label: 'dashboard.order_count_scaled'.tr(),
                labelColor: AppColors.greyBlueColor,
              ),
              Gap(16.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: AppColors.offWhiteColor,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  'Monthly',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 12.sp,
                    fontWeight: FontWeightHelper.medium,
                    color: AppColors.blackColor,
                  ),
                ),
              ),
            ],
          ),
          Gap(24.h),

          // ── Line Chart ───────────────────────────────────────────────
          Expanded(
            child: LineChart(
              LineChartData(
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => AppColors.mainDarkBlueColor,
                    getTooltipItems: (touchedSpots) => touchedSpots.map((spot) {
                      // barIndex 1 is the order line (plotted scaled) — divide
                      // by the scale factor to report the real order count.
                      final isOrders = spot.barIndex == 1;
                      final realValue = isOrders ? spot.y / orderScale : spot.y;
                      final label = isOrders ? 'Order Count' : 'Sales Revenue';
                      return LineTooltipItem(
                        '$label: ${_axisLabel(realValue)}',
                        TextStyle(
                          fontFamily: FontFamilyHelper.cairo,
                          fontSize: 12.sp,
                          fontWeight: FontWeightHelper.medium,
                          color: Colors.white,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: horizontalInterval,
                  getDrawingHorizontalLine: (_) => const FlLine(
                    color: Color(0xFFE2E8F0),
                    strokeWidth: 1,
                    dashArray: [6, 4],
                  ),
                ),
                titlesData: FlTitlesData(
                  // Left axis — Sales Revenue (real values).
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: horizontalInterval,
                      reservedSize: 44,
                      getTitlesWidget: (value, meta) {
                        if (value > maxY) return const SizedBox.shrink();
                        return Padding(
                          padding: EdgeInsets.only(right: 6.w),
                          child: Text(
                            _axisLabel(value),
                            style: TextStyle(
                              fontFamily: FontFamilyHelper.cairo,
                              fontSize: 11.sp,
                              fontWeight: FontWeightHelper.medium,
                              color: AppColors.mainDarkBlueColor,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Right axis — Order Count (real values, un-scaled).
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: maxOrders > 0,
                      interval: horizontalInterval,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        if (value > maxY) return const SizedBox.shrink();
                        return Padding(
                          padding: EdgeInsets.only(left: 6.w),
                          child: Text(
                            _axisLabel(value / orderScale),
                            style: TextStyle(
                              fontFamily: FontFamilyHelper.cairo,
                              fontSize: 11.sp,
                              fontWeight: FontWeightHelper.medium,
                              color: AppColors.greyBlueColor,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      reservedSize: 36,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= effectiveLabels.length) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          effectiveLabels[idx],
                          style: TextStyle(
                            fontFamily: FontFamilyHelper.cairo,
                            fontSize: 16.sp,
                            fontWeight: FontWeightHelper.bold,
                            color: AppColors.mainDarkBlueColor,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: maxX,
                minY: 0,
                maxY: maxY,
                lineBarsData: [
                  LineChartBarData(
                    spots: effectiveSales,
                    isCurved: true,
                    preventCurveOverShooting: true,
                    curveSmoothness: 0.45,
                    color: AppColors.mainDarkBlueColor,
                    barWidth: 3.5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.mainDarkBlueColor.withValues(
                        alpha: 0.07,
                      ),
                    ),
                  ),
                  LineChartBarData(
                    spots: scaledOrders,
                    isCurved: true,
                    preventCurveOverShooting: true,
                    curveSmoothness: 0.45,
                    color: AppColors.greyBlueColor,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.greyBlueColor.withValues(alpha: 0.05),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final Color labelColor;

  const _LegendDot({
    required this.color,
    required this.label,
    required this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9.w,
          height: 9.h,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        Gap(6.w),
        Text(
          label,
          style: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 16.sp,
            fontWeight: FontWeightHelper.medium,
            color: labelColor,
          ),
        ),
      ],
    );
  }
}
