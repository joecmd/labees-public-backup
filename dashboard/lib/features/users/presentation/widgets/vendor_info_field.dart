import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';

/// A labelled info row used inside vendor detail info cards.
/// In view mode shows plain text; in edit mode shows a [TextField].
class VendorInfoField extends StatelessWidget {
  final String label;
  final String value;
  final bool isEditing;
  final TextEditingController? controller;
  final Widget? trailing; // e.g. a dropdown icon
  final String? Function(String?)? validator;

  const VendorInfoField({
    super.key,
    required this.label,
    required this.value,
    this.isEditing = false,
    this.controller,
    this.trailing,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 13.sp,
              fontWeight: FontWeightHelper.medium,
              color: AppColors.greyBlueColor,
            ),
          ),
          SizedBox(height: 4.h),
          if (isEditing)
            Row(
              children: [
                Expanded(
                  child: AppTextFormField(
                    hintText: '',
                    // Controllers are seeded by the screen on entering edit
                    // mode; binding plainly here avoids resetting the field
                    // (and losing user edits) on every rebuild.
                    controller: controller,
                    validator: validator ?? (_) => null,
                    inputStyle: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 14.sp,
                      color: AppColors.mainDarkBlueColor,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6.r),
                      borderSide: BorderSide(
                        color: AppColors.greyBlueColor.withValues(alpha: 0.4),
                        width: 0.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6.r),
                      borderSide: BorderSide(
                        color: AppColors.greyBlueColor.withValues(alpha: 0.4),
                        width: 0.5,
                      ),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 8.h,
                    ),
                  ),
                ),
                if (trailing != null)
                  Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: trailing!,
                  ),
              ],
            )
          else
            Text(
              value,
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 14.sp,
                fontWeight: FontWeightHelper.medium,
                color: AppColors.mainDarkBlueColor,
              ),
            ),
        ],
      ),
    );
  }
}
