import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/services/auth_intent_service.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/widgets/app_text_button.dart';

/// "Sign in to continue" nudge (Stage 2.5, Part B). A dismissible bottom sheet
/// shown when a guest hits a gated action (checkout, or favorite). It never
/// blocks browsing — dismissing just cancels the gated action.
///
/// Primary = Continue with Google (the Google flow is wired in the Google-auth
/// step; until then it triggers [onGoogle] if provided, else routes to the auth
/// screen). Secondary = Sign up / Log in → the full auth screen.
Future<void> showSignInNudge(
  BuildContext context, {
  String headline = 'Sign in to continue',
  String message = 'Please log in or create an account to continue.',
  VoidCallback? onGoogle,
  FutureOr<void> Function()? onAuthenticated,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.whiteColor,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Grab handle.
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.heavyOffWhiteColor,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          Gap(16.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  headline,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(ctx).pop(),
                icon: Icon(Icons.close, color: AppColors.greyColor),
              ),
            ],
          ),
          Gap(4.h),
          Text(
            message,
            style: TextStyle(fontSize: 14.sp, color: AppColors.greyColor),
          ),
          Gap(20.h),
          // Primary: Continue with Google.
          AppTextButton(
            text: 'Continue with Google',
            backgroundColor: AppColors.mainDarkBlueColor,
            onPressed: () {
              AuthIntentService.instance.remember(onAuthenticated);
              Navigator.of(ctx).pop();
              if (onGoogle != null) {
                onGoogle();
              } else {
                context.router.push(const LoginRoute());
              }
            },
          ),
          Gap(12.h),
          // Secondary: Sign up / Log in → full auth screen.
          AppTextButton(
            text: 'Sign up / Log in',
            backgroundColor: Colors.transparent,
            borderSide: BorderSide(color: AppColors.mainDarkBlueColor),
            textStyle: TextStyle(
              fontSize: 15.sp,
              color: AppColors.mainDarkBlueColor,
              fontWeight: FontWeight.w600,
            ),
            onPressed: () {
              AuthIntentService.instance.remember(onAuthenticated);
              Navigator.of(ctx).pop();
              context.router.push(const LoginRoute());
            },
          ),
        ],
      ),
    ),
  );
}
