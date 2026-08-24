import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/forget_password/presentation/cubits/foreget_password_cubit.dart';

class DidntReceiveCode extends StatelessWidget {
  const DidntReceiveCode({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: "${context.tr(LocaleKeys.auth_didntReceiveCode)} ",
            style: TextStyles.cairo15DarkBlueRegular,
          ),
          TextSpan(
            text: context.tr(LocaleKeys.auth_resend),
            style: TextStyles.cairo15TealRegular,
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                context.read<ForgetPasswordCubit>().resendCode(phoneNumber);
              },
          ),
        ],
      ),
    );
  }
}
