import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';

/// Stat card used in the Vendor Details screen header.
/// Supports an optional growth line and a subtitle note.
class VendorDetailStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String title;
  final String value;
  final String? growthLabel;
  final Color? growthColor;
  final String? note;

  const VendorDetailStatCard({
    super.key,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.title,
    required this.value,
    this.growthLabel,
    this.growthColor,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 219.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.all(14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                        fontSize: 22.sp,
                        fontWeight: FontWeightHelper.bold,
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 38.w,
                height: 44.h,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(9.r),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 7.w,
                    vertical: 10.h,
                  ),
                  child: FittedBox(
                    child: Icon(icon, color: iconColor, size: 20.sp),
                  ),
                ),
              ),
            ],
          ),
          if (growthLabel != null) ...[
            SizedBox(height: 6.h),
            Row(
              children: [
                Icon(
                  Icons.trending_up,
                  size: 14.sp,
                  color: growthColor ?? Colors.green,
                ),
                SizedBox(width: 4.w),
                Text(
                  growthLabel!,
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 11.sp,
                    fontWeight: FontWeightHelper.medium,
                    color: growthColor ?? Colors.green,
                  ),
                ),
              ],
            ),
          ],
          if (note != null) ...[
            SizedBox(height: 6.h),
            Text(
              note!,
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 11.sp,
                fontWeight: FontWeightHelper.medium,
                color: AppColors.greyBlueColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
