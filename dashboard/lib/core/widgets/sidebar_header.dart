import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';

/// Dark-blue header strip shared by both vendor and admin sidebars.
/// Contains the white Labees wordmark.
class SidebarHeader extends StatelessWidget {
  const SidebarHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 75.h,
      width: double.infinity,
      color: AppColors.mainDarkBlueColor,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Image.asset(
          AppImages.wordmarkWhite,
          width: 132.w,
          height: 52.h,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
