import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';

class AppCounter extends StatelessWidget {
  const AppCounter({
    super.key,
    required this.currentIndex,
    required this.totalItems,
  });
  final int currentIndex;
  final int totalItems;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.blackColor.withAlpha((255 * 0.6).round()),
        border: Border.all(color: AppColors.whiteColor, width: 1.5),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text.rich(
        TextSpan(
          style: TextStyles.cairo16WhiteSemiBold,
          children: [
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Text("$currentIndex", style: TextStyles.cairo16WhiteSemiBold),
            ),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Text("/", style: TextStyles.cairo20WhiteSemiBold),
            ),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Text("$totalItems", style: TextStyles.cairo16WhiteSemiBold),
            ),
          ],
        ),
      ),
    );
  }
}
