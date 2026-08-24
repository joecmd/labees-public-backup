import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';

class AddProductGeneralInfoCard extends StatelessWidget {
  const AddProductGeneralInfoCard({
    super.key,
    required this.nameController,
    required this.nameArController,
    required this.descriptionController,
    required this.descriptionArController,
    this.nameValidator,
    this.nameArValidator,
    this.descriptionValidator,
    this.descriptionArValidator,
  });

  final TextEditingController nameController;
  final TextEditingController nameArController;
  final TextEditingController descriptionController;
  final TextEditingController descriptionArController;
  final String? Function(String?)? nameValidator;
  final String? Function(String?)? nameArValidator;
  final String? Function(String?)? descriptionValidator;
  final String? Function(String?)? descriptionArValidator;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('General Information', style: TextStyles.cairo20DarkBlueBold),
          Gap(20.h),

          // Name Product (English)
          Text(
            'add_product.name_en'.tr(),
            style: TextStyles.cairo14DarkBlueMedium,
          ),
          Gap(8.h),
          _buildTextField(
            hintText: '',
            controller: nameController,
            validator: nameValidator,
          ),

          Gap(16.h),

          // Name Product (Arabic)
          Text(
            'add_product.name_ar'.tr(),
            style: TextStyles.cairo14DarkBlueMedium,
          ),
          Gap(8.h),
          _buildTextField(
            hintText: '',
            controller: nameArController,
            validator: nameArValidator,
          ),

          Gap(20.h),

          // Description Product (English)
          Text(
            'add_product.description_en'.tr(),
            style: TextStyles.cairo14DarkBlueMedium,
          ),
          Gap(8.h),
          _buildTextField(
            hintText: '',
            controller: descriptionController,
            maxLines: 5,
            minHeight: 120.h,
            validator: descriptionValidator,
          ),

          Gap(16.h),

          // Description Product (Arabic)
          Text(
            'add_product.description_ar'.tr(),
            style: TextStyles.cairo14DarkBlueMedium,
          ),
          Gap(8.h),
          _buildTextField(
            hintText: '',
            controller: descriptionArController,
            maxLines: 5,
            minHeight: 120.h,
            validator: descriptionArValidator,
          ),

          // Gender removed: no `gender` field exists in the product model, so the
          // radios were non-persisting UI. Kept out until the backend supports it.
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String hintText,
    TextEditingController? controller,
    int maxLines = 1,
    double? minHeight,
    String? Function(String?)? validator,
  }) {
    return AppTextFormField(
      hintText: hintText,
      controller: controller,
      maxLines: maxLines,
      validator: validator ?? (_) => null,
      inputStyle: TextStyles.cairo14DarkBlueRegular,
      hintStyle: TextStyles.cairo14greyBlueRegular,
      fillColor: AppColors.whiteColor,
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15.r),
        borderSide: const BorderSide(color: Colors.transparent),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15.r),
        borderSide: const BorderSide(color: Colors.transparent),
      ),
    );
  }
}
