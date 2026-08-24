import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';

class AppSectionItem extends StatelessWidget {
  const AppSectionItem({
    super.key,
    required this.title,
    this.subtitle,
    required this.prefixIcon,
    this.trailingWidget,
    this.onTap,
  });
  final String title;
  final String? subtitle;
  final IconData prefixIcon;
  final Widget? trailingWidget;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: AppColors.offWhiteColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: SizedBox(
                    width: 24.w,
                    height: 24.w,
                    child: FittedBox(
                      child: Icon(
                        prefixIcon,
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                  ),
                ),
              ),
              Gap(16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyles.cairo16DarkBlueRegular),
                    if (subtitle != null)
                      Text(subtitle!, style: TextStyles.cairo14greyBlueRegular),
                  ],
                ),
              ),
              Gap(8.w),
              trailingWidget ??
                  Icon(
                    Icons.arrow_forward,
                    size: 26.sp,
                    color: AppColors.greyBlueColor,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
