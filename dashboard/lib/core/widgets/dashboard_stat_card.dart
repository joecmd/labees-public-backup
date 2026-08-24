import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';

class DashboardStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const DashboardStatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 24.h),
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
            // Dark icon badge
            Row(
              children: [
                Container(
                  width: 40.r,
                  height: 40.r,
                  decoration: BoxDecoration(
                    color: AppColors.mainDarkBlueColor,
                    borderRadius: BorderRadius.circular(9.r),
                  ),
                  padding: EdgeInsets.all(8.r),
                  child: FittedBox(
                    child: Icon(icon, color: Colors.white, size: 20.sp),
                  ),
                ),
                Gap(14.w),
                // Label — Cairo Medium 16px black. Expanded + ellipsis so a long
                // label (e.g. "Total Brand Owners") can't overflow the Row and
                // create a non-interactive dead zone when the card is narrow
                // (part of the zoom/responsive click-blocking issue).
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 16.sp,
                      fontWeight: FontWeightHelper.medium,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
            Gap(8.h),
            // Value — Changa Bold 25px #263141
            Text(
              value,
              style: TextStyle(
                fontFamily: FontFamilyHelper.changa,
                fontSize: 25.sp,
                fontWeight: FontWeightHelper.bold,
                color: AppColors.mainDarkBlueColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
