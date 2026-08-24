// T017r [US1]: CreateAccountText — extracted per constitution §VIII Rule 3.
//
// Mixed-style text ("Don't have an account? " plain + "Create Account" teal
// tappable) requires RichText/TextSpan and cannot be expressed with a single
// Text widget style, so it qualifies for extraction per §VIII-Rule 3.
// The [onTap] callback is injected so navigation remains in the screen layer.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';

/// "Don't have an account? **Create Account**" composite text widget.
///
/// The "Create Account" span is tappable; the [onTap] callback should navigate
/// to [CreateAccountScreen] (caller decides the route — no hard import here).
///
/// Usage:
/// ```dart
/// CreateAccountText(
///   onTap: () => context.go(CreateAccountScreen.routePath),
/// )
/// ```
class CreateAccountText extends StatelessWidget {
  const CreateAccountText({super.key, required this.onTap});

  /// Called when the "Create Account" tappable span is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 15.sp,
            fontWeight: FontWeightHelper.semiBold,
            color: AppColors.mainDarkBlueColor,
          ),
          children: [
            const TextSpan(text: 'Want to sell on Labees? '),
            TextSpan(
              text: 'Apply as a designer',
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 16.sp,
                fontWeight: FontWeightHelper.semiBold,
                color: AppColors.greyBlueColor,
              ),
              recognizer: TapGestureRecognizer()..onTap = onTap,
            ),
          ],
        ),
      ),
    );
  }
}
