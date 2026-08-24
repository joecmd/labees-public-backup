import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/features/users/data/models/vendor_revenue_chart_model.dart';

/// Monthly revenue bar chart for the Vendor Details performance card.
/// Renders real [VendorRevenueChartModel] data with a relative Y scale so bars
/// never overshoot — the tallest bar always reaches full height.
class VendorRevenueChart extends StatelessWidget {
  final VendorRevenueChartModel chart;

  const VendorRevenueChart({super.key, required this.chart});

  @override
  Widget build(BuildContext context) {
    final points = chart.data;
    if (points.isEmpty) return const SizedBox.shrink();

    final maxRevenue = points
        .map((p) => p.revenue)
        .reduce((a, b) => a > b ? a : b);

    return LayoutBuilder(
      builder: (context, constraints) {
        final double chartHeight = 250.h;
        final double barWidth =
            (constraints.maxWidth - 16.w) / points.length - 4.w;

        return SizedBox(
          height: chartHeight + 24.h,
          child: Column(
            children: [
              Expanded(
                // FR-018: horizontal gridlines behind the bars, matching the
                // Sales Performance chart configuration (color 0xFFE2E8F0,
                // dashed [6,4], 4 intervals) for visual parity.
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: const _ChartGridlinePainter(),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(points.length, (i) {
                        final hasData = maxRevenue > 0;
                        final normalised = hasData
                            ? points[i].revenue / maxRevenue
                            : 0.0;
                        final isMax =
                            hasData && points[i].revenue == maxRevenue;
                        final isZero = points[i].revenue <= 0;
                        // FR-018 edge case: zero-value vendors get a faint
                        // placeholder bar so the chart never renders empty.
                        final barHeight = isZero
                            ? 4.h
                            : chartHeight * normalised;
                        final barColor = isZero
                            ? AppColors.greyBlueColor.withValues(alpha: 0.2)
                            : (isMax
                                  ? AppColors.mainDarkBlueColor
                                  : AppColors.greyBlueColor.withValues(
                                      alpha: 0.5,
                                    ));
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.w),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 600),
                                  curve: Curves.easeOut,
                                  width: barWidth,
                                  height: barHeight,
                                  decoration: BoxDecoration(
                                    color: barColor,
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(4.r),
                                      topRight: Radius.circular(4.r),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 6.h),
              Row(
                children: List.generate(points.length, (i) {
                  return Expanded(
                    child: Text(
                      _shortLabel(points[i].date),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: FontFamilyHelper.cairo,
                        fontSize: 11.sp,
                        fontWeight: FontWeightHelper.medium,
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Converts an ISO date string (e.g. "2024-11" or "2024-11-01") to a
  /// short 3-letter month label ("Nov").
  static const _months = [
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

  String _shortLabel(String date) {
    final parts = date.split('-');
    if (parts.length >= 2) {
      final month = int.tryParse(parts[1]);
      if (month != null && month >= 1 && month <= 12) {
        return _months[month - 1];
      }
    }
    return date.length > 3 ? date.substring(0, 3) : date;
  }
}

/// Dashed horizontal gridlines behind the revenue bars. Mirrors the Sales
/// Performance chart's `FlGridData` (color 0xFFE2E8F0, dash [6,4], strokeWidth
/// 1) with 5 lines = 4 intervals (its `horizontalInterval` is maxY / 4).
class _ChartGridlinePainter extends CustomPainter {
  const _ChartGridlinePainter();

  static const int _lineCount =
      5; // 4 intervals, like maxY/4 in the sales chart
  static const double _dash = 6;
  static const double _gap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1;
    for (int i = 0; i < _lineCount; i++) {
      final y = size.height * i / (_lineCount - 1);
      double x = 0;
      while (x < size.width) {
        final end = (x + _dash) > size.width ? size.width : x + _dash;
        canvas.drawLine(Offset(x, y), Offset(end, y), paint);
        x += _dash + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ChartGridlinePainter oldDelegate) => false;
}
