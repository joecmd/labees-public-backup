import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';

class ManageProductsSearchBar extends StatelessWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onTextChangingStops;

  const ManageProductsSearchBar({
    super.key,
    this.controller,
    this.onTextChangingStops,
  });

  @override
  Widget build(BuildContext context) {
    return AppTextFormField(
      hintText: 'common.search'.tr(),
      controller: controller,
      preffixWidget: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        child: Icon(
          Icons.search,
          size: 20.sp,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
      validator: (_) => null,
      hintStyle: TextStyles.cairo16BlackRegular,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.r),
        borderSide: BorderSide(color: AppColors.offWhiteColor, width: 1.3),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.r),
        borderSide: BorderSide(color: AppColors.offWhiteColor, width: 1.3),
      ),
      fillColor: AppColors.offWhiteColor,
      contentPadding: EdgeInsets.symmetric(vertical: 12.h),
      onTextChangingStops: onTextChangingStops,
    );
  }
}
