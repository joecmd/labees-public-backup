
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class AppPercentSlider extends StatelessWidget {
  const AppPercentSlider({
    super.key,
    required this.deliveryStatus,
  });

  final int deliveryStatus;

  @override
  Widget build(BuildContext context) {
    return LinearPercentIndicator(
      animation: true,
      animationDuration: 1000,
      lineHeight: 8.h,
      percent: deliveryStatus / 100,
      backgroundColor: AppColors.offWhiteColor,
      progressColor: AppColors.mainDarkBlueColor,
      barRadius: Radius.circular(4),
      padding: EdgeInsets.zero,
    );
  }
}
