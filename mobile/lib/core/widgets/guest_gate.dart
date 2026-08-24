import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/services/auth_intent_service.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/widgets/app_text_button.dart';

/// Gates account-only screens (Profile, Edit Profile, My Orders) for guests
/// (Stage 2.5). Signed-in users see [child]; guests see a "not logged in" panel
/// with a button that routes to the auth screen.
class GuestGate extends StatelessWidget {
  const GuestGate({
    super.key,
    required this.child,
    this.message = 'You are not logged in',
    this.subtitle = 'Sign in to view this page.',
    this.onAuthenticated,
  });

  final Widget child;
  final String message;
  final String subtitle;
  final FutureOr<void> Function()? onAuthenticated;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AuthIntentService.instance,
      builder: (context, _) => FutureBuilder<bool>(
        key: ValueKey(AuthIntentService.instance.revision),
        future: SharedPrefHelper.isLoggedIn(),
        builder: (context, snap) {
          if (!snap.hasData) return const SizedBox.shrink();
          if (snap.data == true) return child;
          return Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 64.sp,
                    color: AppColors.greyColor,
                  ),
                  Gap(16.h),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.mainDarkBlueColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Gap(8.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.greyColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Gap(20.h),
                  SizedBox(
                    width: double.infinity,
                    child: AppTextButton(
                      text: 'Sign in',
                      backgroundColor: AppColors.mainDarkBlueColor,
                      onPressed: () {
                        AuthIntentService.instance.remember(onAuthenticated);
                        context.router.push(const LoginRoute());
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
