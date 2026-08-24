import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';

class ReviewCard extends StatelessWidget {
  final String reviewerName;
  final String reviewDate;
  final int starRating;
  final String reviewText;
  final String? avatarUrl;

  const ReviewCard({
    super.key,
    required this.reviewerName,
    required this.reviewDate,
    required this.starRating,
    required this.reviewText,
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (avatarUrl != null)
              CircleAvatar(
                radius: 20.r,
                backgroundImage: NetworkImage(avatarUrl!),
              )
            else
              CircleAvatar(
                radius: 20.r,
                backgroundColor: AppColors.greyBlueColor,
                child: Icon(Icons.person, color: AppColors.whiteColor, size: 20.sp),
              ),
            Gap(12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(reviewerName, style: TextStyles.cairo16DarkBlueMedium),
                  Gap(4.h),
                  Text(reviewDate, style: TextStyles.cairo14greyBlueMedium),
                ],
              ),
            ),
          ],
        ),
        Gap(12.h),
        Row(
          children: List.generate(
            5,
            (index) => Padding(
              padding: EdgeInsets.only(right: 2.w),
              child: Icon(
                index < starRating ? Icons.star : Icons.star_border,
                color: const Color(0xFFeab308),
                size: 20.sp,
              ),
            ),
          ),
        ),
        Gap(12.h),
        Text(reviewText, style: TextStyles.cairo16GreyBlueRegular),
      ],
    );
  }
}
