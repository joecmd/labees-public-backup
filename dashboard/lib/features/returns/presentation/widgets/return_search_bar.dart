import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';

class ReturnSearchBar extends StatelessWidget {
  final ValueChanged<String>? onChanged;

  const ReturnSearchBar({super.key, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: AppTextFormField(
        onTextChangingStops: onChanged,
        hintText: 'Search  Order, Customer...',
        preffixWidget: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Icon(
            Icons.search,
            size: 20.sp,
            color: AppColors.greyBlueColor,
          ),
        ),
        validator: (_) => null,
        hintStyle: TextStyles.cairo16GreyBlueRegular,
        inputStyle: TextStyles.cairo16GreyBlueRegular,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(color: Colors.white, width: 0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(color: Colors.white, width: 0),
        ),
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(vertical: 12.h),
      ),
    );
  }
}
