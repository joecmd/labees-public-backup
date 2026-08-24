
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_form_field.dart';

class EditProfileField extends StatelessWidget {
  const EditProfileField({
    super.key,
    required this.title,
    this.suffixWidget,
    this.preffixWidget,
    this.controller,
    this.readOnly = false,
    required this.validator,
  });
  final String title;
  final Widget? suffixWidget;
  final Widget? preffixWidget;
  final TextEditingController? controller;
  final bool readOnly;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyles.cairo18DarkBlueBold),
        Gap(8.h),
        AppTextFormField(
          hintText: title,
          readOnly: readOnly,
          hintStyle: TextStyles.cairo16GreyBlueRegular,
          controller: controller,
          fillColor: AppColors.offWhiteColor,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          suffixWidget: suffixWidget,
          preffixWidget: preffixWidget,
          validator: (value) {
            return validator(value);
          },
        ),
      ],
    );
  }
}
