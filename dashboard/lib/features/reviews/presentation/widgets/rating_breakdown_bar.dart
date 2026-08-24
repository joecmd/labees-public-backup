import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';

class RatingBreakdownBar extends StatelessWidget {
  final int starCount;
  final double percentage;

  const RatingBreakdownBar({
    super.key,
    required this.starCount,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 20.w,
          child: Text(
            '$starCount',
            style: TextStyles.cairo14BlackRegular,
            textAlign: TextAlign.center,
          ),
        ),
        Gap(12.w),
        Expanded(
          child: Container(
            height: 8.h,
            decoration: BoxDecoration(
              color: AppColors.offWhiteColor,
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: Row(
              children: [
                Flexible(
                  flex: (percentage * 100).toInt(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFeab308),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
                Flexible(
                  flex: (100 - (percentage * 100)).toInt(),
                  child: SizedBox.expand(child: Container()),
                ),
              ],
            ),
          ),
        ),
        Gap(12.w),
        SizedBox(
          width: 40.w,
          child: Text(
            '${(percentage * 100).toStringAsFixed(0)}%',
            style: TextStyles.cairo14greyBlueMedium,
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
