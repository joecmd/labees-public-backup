import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/styles.dart';

class AlreadyHaveAccount extends StatelessWidget {
  const AlreadyHaveAccount({super.key});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: "${context.tr(LocaleKeys.auth_alreadyHaveAccount)} ",
            style: TextStyles.cairo14BlackRegular,
          ),
          TextSpan(
            text: context.tr(LocaleKeys.auth_login),
            style: TextStyles.cairo14BlueRegular,
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                context.router.pop();
              },
          ),
        ],
      ),
    );
  }
}
