import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:timelines_plus/timelines_plus.dart';

/// Selectable user-type card for the Add New User screen.
class AddNewUserTypeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const AddNewUserTypeCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10.r),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          // height: 142.h,
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.mainDarkBlueColor : Colors.white,
            borderRadius: BorderRadius.circular(10.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 16,
                spreadRadius: 1,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.2)
                      : AppColors.mainDarkBlueColor,
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: Icon(icon, size: 20.sp, color: Colors.white),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: FontFamilyHelper.cairo,
                        fontSize: 16.sp,
                        fontWeight: FontWeightHelper.bold,
                        color: isSelected
                            ? Colors.white
                            : AppColors.mainDarkBlueColor,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      description,
                      maxLines: 2,
                      style: TextStyle(
                        fontFamily: FontFamilyHelper.cairo,
                        fontSize: 13.sp,
                        fontWeight: FontWeightHelper.medium,
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.85)
                            : AppColors.mainDarkBlueColor,
                        overflow: TextOverflow.ellipsis,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-width horizontal stepper header built with timelines_plus.
///
/// Uses a [Row] + [Expanded] connectors so the stepper always stretches
/// to fill its parent. [SolidLineConnector] and [TimelineTheme] from
/// timelines_plus handle the connecting lines.
///
/// [steps] is the ordered list of step labels.
/// [activeIndex] is the 0-based index of the currently active step;
/// every step at or before it is rendered as active/filled.
class AddNewUserStepperRow extends StatelessWidget {
  final List<String> steps;
  final int activeIndex;

  const AddNewUserStepperRow({
    super.key,
    required this.steps,
    this.activeIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    // TimelineTheme sets direction so SolidLineConnector draws horizontally.
    return TimelineTheme(
      data: TimelineThemeData(direction: Axis.horizontal),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            // Connector line between two steps.
            final leftIdx = i ~/ 2;
            return Expanded(
              child: Padding(
                // Offset by half the circle height to vertically centre the line.
                padding: EdgeInsets.only(top: 23.w),
                child: SolidLineConnector(
                  thickness: 2,
                  color: leftIdx < activeIndex
                      ? AppColors.mainDarkBlueColor
                      : AppColors.offWhiteColor,
                ),
              ),
            );
          }

          // Step node (circle + label).
          final idx = i ~/ 2;
          final active = idx <= activeIndex;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 47.w,
                height: 47.w,
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.mainDarkBlueColor
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  border: active
                      ? null
                      : Border.all(
                          color: AppColors.mainDarkBlueColor,
                          width: 1.5,
                        ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${idx + 1}',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.changa,
                    fontSize: 22.sp,
                    fontWeight: FontWeightHelper.bold,
                    color: active ? Colors.white : AppColors.mainDarkBlueColor,
                  ),
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                steps[idx],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 13.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: AppColors.mainDarkBlueColor,
                  height: 1.3,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

/// Numbered section title badge used inside the Add New User form card.
class AddNewUserSectionTitle extends StatelessWidget {
  final String number;
  final String title;

  const AddNewUserSectionTitle({
    super.key,
    required this.number,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 33.r,
          height: 33.r,
          decoration: const BoxDecoration(
            color: AppColors.greyBlueColor,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 14.sp,
              fontWeight: FontWeightHelper.bold,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Text(
          title,
          style: TextStyle(
            fontFamily: FontFamilyHelper.changa,
            fontSize: 22.sp,
            fontWeight: FontWeightHelper.bold,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
      ],
    );
  }
}

/// Labelled form field used across the Add New User form sections.
class AddNewUserFormField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;
  final String? Function(String?)? validator;

  const AddNewUserFormField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
    this.validator,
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
            fontSize: 14.sp,
            fontWeight: FontWeightHelper.bold,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
        SizedBox(height: 6.h),
        AppTextFormField(
          fillColor: AppColors.whiteColor,
          borderRadius: 11.r,
          hintText: hint,
          controller: controller,
          validator: validator ?? (_) => null,
          maxLines: maxLines,
          readOnly: readOnly,
          onTap: onTap,
          inputStyle: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 14.sp,
            color: AppColors.mainDarkBlueColor,
          ),
          hintStyle: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 13.sp,
            color: AppColors.greyBlueColor.withValues(alpha: 0.7),
          ),
          preffixIcon: prefixIcon,
          suffixWidget: suffixIcon != null
              ? Icon(suffixIcon, size: 18.sp, color: AppColors.greyBlueColor)
              : null,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11.r),
            borderSide: BorderSide(color: AppColors.offWhiteColor, width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11.r),
            borderSide: BorderSide(color: AppColors.offWhiteColor, width: 2),
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: prefixIcon == null ? 14.w : 4.w,
            vertical: 10.h,
          ),
        ),
      ],
    );
  }
}
