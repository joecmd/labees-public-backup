import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';

/// Displays a summary statistic card in admin dashboard screens.
///
/// Shows an icon container, a title, and a value.
class AppStatCard extends StatelessWidget {
  final Widget iconWidget;
  final Color iconBgColor;
  final String title;
  final String value;
  final double? borderRadius;
  final bool expand;

  const AppStatCard({
    super.key,
    required this.iconWidget,
    required this.iconBgColor,
    required this.title,
    required this.value,
    this.borderRadius,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius ?? 10.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon container
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                height: double.infinity,
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(9.r),
                ),
                child: FittedBox(child: iconWidget),
              ),
            ),
            SizedBox(width: 12.w),
            // Title + value
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 14.sp,
                      fontWeight: FontWeightHelper.bold,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.changa,
                      fontSize: 20.sp,
                      fontWeight: FontWeightHelper.bold,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return expand ? Expanded(child: card) : card;
  }
}
