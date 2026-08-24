import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';

class ProductRatingSummary extends StatelessWidget {
  final String productName;
  final double rating;
  final int reviewCount;

  const ProductRatingSummary({
    super.key,
    required this.productName,
    required this.rating,
    required this.reviewCount,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          productName,
          style: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 32.sp,
            fontWeight: FontWeightHelper.bold,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
        Gap(12.h),
        Text(
          '$rating · $reviewCount reviews',
          style: TextStyles.cairo14greyBlueMedium,
        ),
      ],
    );
  }
}
