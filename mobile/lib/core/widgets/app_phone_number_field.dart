import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';

class AppPhoneNumberField extends StatelessWidget {
  const AppPhoneNumberField({
    super.key,
    this.contentPadding,
    this.hintStyle,
    required this.hintText,
    this.preffixIcon,
    this.preffixWidget,
    this.suffixIcon,
    this.suffixWidget,
    this.enabledBorder,
    this.focusedBorder,
    this.inputStyle,
    // required this.validator,
    this.controller,
    required this.invalidNumberMessage,
  });
  final EdgeInsets? contentPadding;
  final TextStyle? hintStyle;
  final String hintText;
  final IconData? preffixIcon;
  final Widget? preffixWidget;
  final IconData? suffixIcon;
  final Widget? suffixWidget;
  final InputBorder? enabledBorder;
  final InputBorder? focusedBorder;
  final TextStyle? inputStyle;
  // final String? Function(PhoneNumber?) validator;
  final TextEditingController? controller;
  final String invalidNumberMessage;

  @override
  Widget build(BuildContext context) {
    // TODO: Replace this package with whatever as validation has no effect.
    return IntlPhoneField(
      controller: controller,
      countries: [countries.firstWhere((country) => country.code == 'QA')],
      autovalidateMode: AutovalidateMode.onUserInteraction,
      initialCountryCode: 'QA',
      showDropdownIcon: false,
      invalidNumberMessage: invalidNumberMessage,
      decoration: InputDecoration(
        isDense: true,
        contentPadding:
            contentPadding ??
            EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        hintStyle: hintStyle ?? TextStyles.cairo15DarkBlueRegular,
        hintText: hintText,
        prefixIcon: preffixIcon != null
            ? Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: contentPadding?.horizontal ?? 12.w,
                ),
                child: Icon(
                  preffixIcon,
                  size: 20.sp,
                  color: AppColors.mainDarkBlueColor,
                ),
              )
            : preffixWidget != null
            ? Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: contentPadding?.horizontal ?? 12.w,
                ),
                child: preffixWidget,
              )
            : null,
        prefixIconConstraints: BoxConstraints(),
        suffixIcon: suffixIcon != null
            ? Icon(suffixIcon, size: 24.sp, color: AppColors.mainDarkBlueColor)
            : suffixWidget,
        enabledBorder:
            enabledBorder ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: AppColors.mainDarkBlueColor,
                width: 1.3,
              ),
            ),
        focusedBorder:
            focusedBorder ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: AppColors.mainDarkBlueColor,
                width: 1.3,
              ),
            ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.redColor, width: 1.3),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.redColor, width: 1.3),
        ),
      ),
      style: inputStyle ?? TextStyles.cairo15DarkBlueRegular,
      // validator: (value) {
      //   debugPrint('Phone number: ${value?.number}');
      //   return validator(value);
      // },
    );
  }
}
