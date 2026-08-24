import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:pinput/pinput.dart';

class AppCodeField extends StatelessWidget {
  const AppCodeField({
    super.key,
    required this.controller,
    required this.validator,
  });
  final TextEditingController? controller;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return Pinput(
      controller: controller,
      length: 6,
      cursor: Center(
        child: Container(
          width: 1.3,
          height: 25.w,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
      separatorBuilder: (index) {
        return SizedBox(
          width: index == 3 - 1 ? 8.w * 3 : 8.w,
          child: index == 3 - 1
              ? Divider(
                  color: AppColors.mainDarkBlueColor,
                  thickness: 1.3,
                  indent: 8.w,
                  endIndent: 8.w,
                )
              : null,
        );
      },
      defaultPinTheme: PinTheme(
        width: 40.w,
        height: 45.w,
        textStyle: TextStyles.cairo24DarkBlueSemiBold,
        decoration: BoxDecoration(
          color: AppColors.offWhiteColor,
          border: Border.all(color: AppColors.blackColor, width: 1.3),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(60),
              blurRadius: 4,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      ),
      focusedPinTheme: PinTheme(
        width: 40.w,
        height: 45.w,
        textStyle: TextStyles.cairo24DarkBlueSemiBold,
        decoration: BoxDecoration(
          color: AppColors.offWhiteColor,
          border: Border.all(color: AppColors.mainDarkBlueColor, width: 2),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(60),
              blurRadius: 4,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      ),
      submittedPinTheme: PinTheme(
        width: 40.w,
        height: 45.w,
        textStyle: TextStyles.cairo24DarkBlueSemiBold,
        decoration: BoxDecoration(
          color: AppColors.offWhiteColor,
          border: Border.all(color: AppColors.blackColor, width: 1.3),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(60),
              blurRadius: 4,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      ),
      errorPinTheme: PinTheme(
        width: 40.w,
        height: 45.w,
        textStyle: TextStyles.cairo24DarkBlueSemiBold,
        decoration: BoxDecoration(
          color: AppColors.offWhiteColor,
          border: Border.all(color: AppColors.redColor, width: 1.3),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(60),
              blurRadius: 4,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      ),
      errorBuilder: (errorText, pin) {
        return SizedBox.shrink();
      },
      onTapOutside: (event) {
        FocusScope.of(context).unfocus();
      },
      onSubmitted: (value) {
        debugPrint("Submitted value: $value");
      },
      validator: (value) {
        return validator(value);
      },
    );
  }
}
