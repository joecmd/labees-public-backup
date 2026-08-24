import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';

/// A labelled form field matching the Figma spec.
/// [fieldHeight] — 32h for profile fields, 56h for password fields.
class EditProfileField extends StatelessWidget {
  final String label;
  final String hintText;
  final bool isObscure;
  final double fieldHeight;
  final TextEditingController? controller;
  final bool readOnly;

  const EditProfileField({
    super.key,
    required this.label,
    this.hintText = '',
    this.isObscure = false,
    this.fieldHeight = 32,
    this.controller,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 16.sp,
            fontWeight: FontWeightHelper.medium,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
        Gap(8.h),
        SizedBox(
          height: fieldHeight.h,
          child: AppTextFormField(
            hintText: hintText,
            validator: (_) => null,
            isObscure: isObscure,
            controller: controller,
            readOnly: readOnly,
            inputStyle: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 16.sp,
              // Disabled treatment: greyed text for read-only fields (FR-003).
              color: readOnly
                  ? AppColors.greyBlueColor
                  : AppColors.mainDarkBlueColor,
            ),
            hintStyle: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 16.sp,
              fontWeight: FontWeightHelper.regular,
              color: AppColors.greyBlueColor,
            ),
            fillColor: readOnly ? AppColors.offWhiteColor : Colors.white,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: fieldHeight == 56 ? 16.h : 6.h,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: const BorderSide(
                color: AppColors.blackColor,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.mainDarkBlueColor,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
