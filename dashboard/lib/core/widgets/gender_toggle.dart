import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_dropdown_field.dart';

/// Male / Female mutually-exclusive toggle.
///
/// Figma: `[Male button] [Or text] [Female button]`
/// Each button: 150w × 54h, 8r border, AppColors.mainDarkBlueColor border.
/// Selected state: filled dark-navy background + white text.
/// Unselected state: transparent background + dark-navy text.
///
/// The selected value is stored in the parent screen widget as a local
/// `Gender?` variable (constitution §VII-3 — simple local UI state).
class GenderToggle extends StatelessWidget {
  const GenderToggle({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  /// Currently selected gender; null means nothing is selected yet.
  final Gender? selected;

  /// Called when the user taps a gender button.
  final ValueChanged<Gender> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _GenderButton(
          label: 'Male',
          gender: Gender.male,
          isSelected: selected == Gender.male,
          onTap: () => onSelected(Gender.male),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Text(
            'Or',
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 16.sp,
              fontWeight: FontWeightHelper.semiBold,
              color: AppColors.mainDarkBlueColor,
            ),
          ),
        ),
        _GenderButton(
          label: 'Female',
          gender: Gender.female,
          isSelected: selected == Gender.female,
          onTap: () => onSelected(Gender.female),
        ),
      ],
    );
  }
}

class _GenderButton extends StatelessWidget {
  const _GenderButton({
    required this.label,
    required this.gender,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final Gender gender;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150.w,
        height: 54.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.mainDarkBlueColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: AppColors.mainDarkBlueColor,
            width: 1.3,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 16.sp,
            fontWeight: FontWeightHelper.semiBold,
            color: isSelected ? Colors.white : AppColors.mainDarkBlueColor,
          ),
        ),
      ),
    );
  }
}

/// Reusable gender **dropdown** control — the same control used on the
/// vendor-creation form (`add_new_user_vendor_info_section.dart`), exposed so
/// it can be dropped into the customer form, Customer Details, and Vendor
/// Details edit modes without overflow (FR-006, FR-017, FR-030).
///
/// Unlike [GenderToggle] (two fixed-width buttons that can overflow narrow
/// columns), this is a width-flexible dropdown. The selected value is held by
/// the parent as a local `Gender?` (constitution §VII-3 — simple UI state).
class GenderDropdownField extends StatelessWidget {
  const GenderDropdownField({
    super.key,
    required this.selected,
    required this.onSelected,
    this.hintText = 'Male',
  });

  /// Currently selected gender; null renders the [hintText].
  final Gender? selected;

  /// Called with the newly selected gender (null when cleared).
  final ValueChanged<Gender?> onSelected;

  final String hintText;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.offWhiteColor, width: 2),
        borderRadius: BorderRadius.circular(11.r),
      ),
      child: AppDropdownField<Gender>(
        hintText: hintText,
        backgroundColor: AppColors.whiteColor,
        value: selected,
        items: const [
          DropdownMenuItem(value: Gender.male, child: Text('Male')),
          DropdownMenuItem(value: Gender.female, child: Text('Female')),
        ],
        onChanged: onSelected,
      ),
    );
  }
}
