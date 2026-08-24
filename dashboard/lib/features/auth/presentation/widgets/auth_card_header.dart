import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';

/// Shared card header used by all auth screens.
///
/// §VIII-Rule 1: self-contained section (logo + language toggle + divider)
/// extracted because it appears identically on all 5 auth screens.
///
/// The language toggle is currently static ("English"). A [onLanguageTap]
/// callback can be wired when localization switching is implemented.
class AuthCardHeader extends StatelessWidget {
  const AuthCardHeader({super.key, this.onLanguageTap});

  final VoidCallback? onLanguageTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 23.w, vertical: 22.h),
          child: Row(
            children: [
              Image.asset(
                AppImages.wordmarkNavy,
                width: 139.w,
                height: 50.h,
                fit: BoxFit.contain,
              ),
              const Spacer(),
              GestureDetector(
                onTap: onLanguageTap,
                child: Container(
                  width: 91.w,
                  height: 34.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.mainDarkBlueColor,
                    border: Border.all(color: AppColors.mainDarkBlueColor),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    'English',
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 16.sp,
                      fontWeight: FontWeightHelper.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Divider(
          height: 1,
          thickness: 0.5,
          color: AppColors.greyBlueColor.withValues(alpha: 0.4),
        ),
      ],
    );
  }
}
