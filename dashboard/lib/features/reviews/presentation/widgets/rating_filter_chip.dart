import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';

class RatingFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const RatingFilterChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppTextButton(
      text: label,
      onPressed: onTap,
      textStyle: TextStyles.cairo14BlackRegular,
      backgroundColor: AppColors.offWhiteColor,
      borderRadius: 8.r,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      buttonMinSize: Size(0, 0),
    );
  }
}
