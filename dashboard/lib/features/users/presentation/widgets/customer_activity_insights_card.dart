import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/features/users/data/models/customer_activity_model.dart';

/// Activity insights sidebar card shown on the Customer Details screen.
/// Shows [activities] in reverse-chronological order (most recent first).
class CustomerActivityInsightsCard extends StatelessWidget {
  final List<CustomerActivityModel> activities;

  const CustomerActivityInsightsCard({super.key, required this.activities});

  @override
  Widget build(BuildContext context) {
    final sorted = [...activities]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.offWhiteColor),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.mainDarkBlueColor.withValues(alpha: 0.2),
            blurRadius: 20.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(19.r),
                topRight: Radius.circular(19.r),
              ),
            ),
            child: Text(
              'Activity Insights',
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 16.sp,
                fontWeight: FontWeightHelper.bold,
                color: AppColors.mainDarkBlueColor,
              ),
            ),
          ),
          Divider(height: 1, color: AppColors.offWhiteColor),

          if (sorted.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              child: Center(
                child: Text(
                  'No activity yet',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 13.sp,
                    color: AppColors.greyBlueColor,
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Column(
                children: [
                  for (int i = 0; i < sorted.length; i++) ...[
                    _ActivityRow(activity: sorted[i]),
                    if (i < sorted.length - 1) ...[
                      SizedBox(height: 12.h),
                      Divider(
                        height: 1,
                        color: AppColors.greyColor.withValues(alpha: 0.2),
                      ),
                      SizedBox(height: 12.h),
                    ],
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final CustomerActivityModel activity;

  const _ActivityRow({required this.activity});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38.w,
          height: 38.h,
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(9.r),
          ),
          child: Icon(
            _iconForType(activity.type),
            color: AppColors.greyBlueColor,
            size: 18.sp,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                activity.description,
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 12.sp,
                  fontWeight: FontWeightHelper.medium,
                  color: AppColors.mainDarkBlueColor,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 2.h),
              Text(
                DateFormat('MMM d, y · h:mm a').format(activity.timestamp),
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 10.sp,
                  color: AppColors.greyBlueColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'order_placed':
        return Icons.shopping_bag_outlined;
      case 'review_added':
        return Icons.star_outline;
      case 'return_requested':
        return Icons.swap_horiz_outlined;
      default:
        return Icons.history_outlined;
    }
  }
}
