import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';

class AcceptTermsAndPrivacy extends StatefulWidget {
  const AcceptTermsAndPrivacy({super.key});

  @override
  State<AcceptTermsAndPrivacy> createState() => _AcceptTermsAndPrivacyState();
}

class _AcceptTermsAndPrivacyState extends State<AcceptTermsAndPrivacy> {
  bool _isChecked = false;
  bool _showError = false;

  @override
  Widget build(BuildContext context) {
    return FormField(
      validator: (value) {
        if (!_isChecked) {
          setState(() {
            _showError = true;
          });
          return context.tr(LocaleKeys.auth_termsAcceptanceError);
        } else {
          setState(() {
            _showError = false;
          });
        }
        return null;
      },
      builder: (field) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Transform.scale(
              scale: 0.8,
              child: Checkbox(
                visualDensity: VisualDensity(
                  horizontal: VisualDensity.minimumDensity,
                  vertical: VisualDensity.minimumDensity,
                ),
                isError: _showError,
                splashRadius: 0,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                value: _isChecked,
                side: _showError
                    ? null
                    : BorderSide(width: 0, color: Colors.transparent),
                onChanged: (value) {
                  setState(() {
                    _isChecked = value ?? false;
                  });
                },
                fillColor: WidgetStatePropertyAll(
                  _isChecked
                      ? AppColors.mainDarkBlueColor
                      : AppColors.greyColor.withAlpha(75),
                ),
                activeColor: Colors.transparent,
                checkColor: AppColors.whiteColor,
              ),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: context.tr(LocaleKeys.auth_termsAndPrivacy_part1),
                      style: TextStyles.cairo12BlackRegular,
                    ),
                    TextSpan(
                      text: context.tr(LocaleKeys.auth_termsAndPrivacy_terms),
                      style: TextStyles.cairo12BlueRegular,
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          // Navigate to terms of service
                        },
                    ),
                    TextSpan(
                      text: context.tr(LocaleKeys.auth_termsAndPrivacy_part2),
                      style: TextStyles.cairo12BlackRegular,
                    ),
                    TextSpan(
                      text: context.tr(LocaleKeys.auth_termsAndPrivacy_privacy),
                      style: TextStyles.cairo12BlueRegular,
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          // Navigate to privacy policy
                        },
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
