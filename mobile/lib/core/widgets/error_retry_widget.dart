import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/localization/locale_keys.g.dart';

class ErrorRetryWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final bool showRetryButton;

  const ErrorRetryWidget({
    super.key,
    required this.message,
    required this.onRetry,
    this.showRetryButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${context.tr(LocaleKeys.common_error)}: $message',
            style: TextStyles.cairo14RedBold,
            textAlign: TextAlign.center,
          ),
          if (showRetryButton) ...[
            Gap(16.h),
            AppTextButton(
              onPressed: onRetry,
              text: context.tr(LocaleKeys.common_retry),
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
  }
}

