import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/features/reviews/presentation/widgets/rating_breakdown_bar.dart';

class RatingBreakdownSection extends StatelessWidget {
  const RatingBreakdownSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RatingBreakdownBar(starCount: 5, percentage: 0.5),
        Gap(12.h),
        RatingBreakdownBar(starCount: 4, percentage: 0.3),
        Gap(12.h),
        RatingBreakdownBar(starCount: 3, percentage: 0.1),
        Gap(12.h),
        RatingBreakdownBar(starCount: 2, percentage: 0.05),
        Gap(12.h),
        RatingBreakdownBar(starCount: 1, percentage: 0.05),
      ],
    );
  }
}
