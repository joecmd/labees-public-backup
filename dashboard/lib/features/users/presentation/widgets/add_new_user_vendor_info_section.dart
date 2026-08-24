import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/helpers/app_dialogs.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/localization/locale_keys.g.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_dropdown_field.dart';
import 'package:labees_dashboard/core/helpers/field_validators.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/add_new_user_form_widgets.dart';

/// "Vendor Information" section (section 01) on the Add New User vendor form.
///
/// Mirrors the layout of the customer "Basic Information" section:
/// full-name row → email + phone row → gender dropdown + DOB date-picker row.
class AddNewUserVendorInfoSection extends StatelessWidget {
  final TextEditingController fullNameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final Gender? selectedGender;
  final ValueChanged<String?> onGenderChanged;
  final CommissionPlan? selectedPlan;
  final ValueChanged<CommissionPlan?> onPlanChanged;
  final TextEditingController dobController;

  const AddNewUserVendorInfoSection({
    super.key,
    required this.fullNameController,
    required this.emailController,
    required this.phoneController,
    required this.selectedGender,
    required this.onGenderChanged,
    required this.selectedPlan,
    required this.onPlanChanged,
    required this.dobController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AddNewUserSectionTitle(
          number: '01',
          title: LocaleKeys.add_user_vendor_info_title.tr(),
        ),
        SizedBox(height: 16.h),
        AddNewUserFormField(
          label: 'Full Name',
          hint: 'e.g. Ahmad Al-Farouk',
          controller: fullNameController,
          prefixIcon: Icons.person_outline,
          validator: (v) => AddUserFieldValidators.name(v, 'Full name'),
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              child: AddNewUserFormField(
                label: 'Email Address',
                hint: 'e.g. ahmad@brand.com',
                controller: emailController,
                prefixIcon: Icons.email_outlined,
                validator: AddUserFieldValidators.email,
              ),
            ),
            SizedBox(width: 24.w),
            Expanded(
              child: AddNewUserFormField(
                label: 'Phone Number',
                hint: '+966509876543',
                controller: phoneController,
                prefixIcon: Icons.phone_outlined,
                validator: AddUserFieldValidators.phone,
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "What's Your Gender?",
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 14.sp,
                      fontWeight: FontWeightHelper.bold,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.offWhiteColor,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(11.r),
                    ),
                    child: AppDropdownField<String>(
                      hintText: 'Male',
                      backgroundColor: AppColors.whiteColor,
                      value: selectedGender == Gender.female ? 'Female' : null,
                      items: const [
                        DropdownMenuItem(value: 'Male', child: Text('Male')),
                        DropdownMenuItem(
                          value: 'Female',
                          child: Text('Female'),
                        ),
                      ],
                      onChanged: onGenderChanged,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 24.w),
            Expanded(
              child: AddNewUserFormField(
                label: 'Date of Birth',
                hint: 'e.g. 1990-01-15',
                controller: dobController,
                suffixIcon: Icons.calendar_today_outlined,
                readOnly: true,
                // Contract: dob is required for POST /admin/brand-owners.
                validator: (v) =>
                    AddUserFieldValidators.required(v, 'Date of birth'),
                onTap: () async {
                  final picked = await AppDialogs.showThemedDatePicker(
                    context,
                    initialDate: DateTime(1990, 1, 1),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now().subtract(
                      const Duration(days: 365 * 18),
                    ),
                  );
                  if (picked != null) {
                    dobController.text =
                        '${picked.year.toString().padLeft(4, '0')}-'
                        '${picked.month.toString().padLeft(2, '0')}-'
                        '${picked.day.toString().padLeft(2, '0')}';
                  }
                },
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        // Commission plan — required. Determines the platform's cut on this
        // vendor's delivered orders. Validator blocks submit if unset.
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Commission Plan',
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 14.sp,
                fontWeight: FontWeightHelper.bold,
                color: AppColors.mainDarkBlueColor,
              ),
            ),
            SizedBox(height: 6.h),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.offWhiteColor, width: 2),
                borderRadius: BorderRadius.circular(11.r),
              ),
              child: AppDropdownField<CommissionPlan>(
                hintText: 'Select a commission plan',
                backgroundColor: AppColors.whiteColor,
                value: selectedPlan,
                items: CommissionPlan.values
                    .map(
                      (plan) => DropdownMenuItem(
                        value: plan,
                        child: Text(plan.label),
                      ),
                    )
                    .toList(),
                onChanged: onPlanChanged,
                validator: (v) =>
                    v == null ? 'Commission plan is required' : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
