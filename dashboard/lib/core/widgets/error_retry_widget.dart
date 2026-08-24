import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';

class ErrorRetryWidget extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;
  final bool showRetryButton;

  const ErrorRetryWidget({super.key, this.message, required this.onRetry,
    this.showRetryButton = true,});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message?? 'Something went wrong.',
            style: TextStyles.cairo14RedBold,
            textAlign: TextAlign.center,
          ),
          if (showRetryButton) ...[
            Gap(16.h),
            AppTextButton(
              onPressed: onRetry,
              text: 'Retry',
              textStyle: TextStyles.cairo16WhiteBold,
              padding: EdgeInsets.symmetric(
                vertical: 8.h,
                horizontal: 16.w,
              ),
              buttonMinSize: const Size(0, 0),
              borderRadius: 200,
            ),
          ],
        ],
      ),
    );
    
    // Center(
    //   child: Column(
    //     mainAxisSize: MainAxisSize.min,
    //     children: [
    //       Icon(Icons.error_outline_rounded, size: 48.sp, color: AppColors.redColor),
    //       Gap(12.h),
    //       Text(
    //         message ?? 'Something went wrong.',
    //         style: TextStyles.cairo16BlackMedium,
    //         textAlign: TextAlign.center,
    //       ),
    //       Gap(16.h),
    //       TextButton.icon(
    //         onPressed: onRetry,
    //         icon: Icon(Icons.refresh_rounded, color: AppColors.mainDarkBlueColor, size: 18.sp),
    //         label: Text('Retry', style: TextStyles.cairo16DarkBlueMedium),
    //       ),
    //     ],
    //   ),
    // );
  }
}
