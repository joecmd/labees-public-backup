import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/features/brands/presentation/screen/brand_profile_screen.dart';

class FavoriteBrand extends StatelessWidget {
  const FavoriteBrand({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 370.h,
      width: 240.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
            child: Image.asset(
              "assets/images/brand_logo.png",
              fit: BoxFit.cover,
              width: 240.w,
              height: 240.w,
            ),
          ),
          Gap(16.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Favorite Brand 1",
                  style: TextStyles.cairo16DarkBlueMedium,
                ),
                Text("Fashion", style: TextStyles.cairo14greyBlueRegular),
                Gap(16.h),
                AppTextButton(
                  text: "View Products",
                  textStyle: TextStyles.cairo14DarkBlueBold,
                  borderRadius: 20,
                  backgroundColor: AppColors.offWhiteColor,
                  buttonMinSize: Size(double.maxFinite, 0),
                  onPressed: () {
                    context.router.pushPath(BrandProfileScreen.path);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
