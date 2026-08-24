import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/signup/presentation/screens/signup_screen.dart';

class DontHaveAccount extends StatelessWidget {
  const DontHaveAccount({super.key});

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        children: [
          TextSpan(
            text: "${context.tr(LocaleKeys.auth_dontHaveAccount)} ",
            style: TextStyles.cairo15DarkBlueRegular,
          ),
          TextSpan(
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                context.router.pushPath(SignupScreen.path);
              },
            text: context.tr(LocaleKeys.auth_signUp),
            style: TextStyles.cairo15TealRegular,
          ),
        ],
      ),
    );
  }
}
