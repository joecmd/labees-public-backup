import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';

class AppSettingTile extends StatelessWidget {
  const AppSettingTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.showToggle = false,
    this.isToggled = false,
    this.onToggleChanged,
    this.onTap,
    this.trailingWidget,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool showToggle;
  final bool isToggled;
  final ValueChanged<bool>? onToggleChanged;
  final VoidCallback? onTap;
  final Widget? trailingWidget;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: AppColors.offWhiteColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Icon(
                  icon,
                  color: AppColors.mainDarkBlueColor,
                  size: 24.sp,
                ),
              ),
            ),
            Gap(16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyles.cairo18DarkBlueBold),
                  if (subtitle != null) ...[
                    Gap(2.h),
                    Text(subtitle!, style: TextStyles.cairo16GreyBlueRegular),
                  ],
                ],
              ),
            ),
            Gap(8.w),
            if (showToggle)
              Switch(
                value: isToggled,
                onChanged: onToggleChanged,
                activeTrackColor: AppColors.mainDarkBlueColor,
                inactiveTrackColor: AppColors.lightGreyColor,
                activeThumbColor: Colors.white,
                inactiveThumbColor: Colors.white,
                trackOutlineColor: WidgetStateProperty.resolveWith((states) {
                  return Colors.transparent;
                }),
              )
            else if (trailingWidget != null)
              trailingWidget!,
          ],
        ),
      ),
    );
  }
}
