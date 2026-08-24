import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';

class ReturnDetailField extends StatelessWidget {
  final String label;
  final String value;

  const ReturnDetailField({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyles.cairo16GreyBlueRegular),
          Gap(4.h),
          Text(
            value,
            style: TextStyles.cairo18BlackBold.copyWith(
              color: AppColors.mainDarkBlueColor,
            ),
          ),
        ],
      ),
    );
  }
}
