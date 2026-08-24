import 'package:cross_file/cross_file.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/helpers/field_validators.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/add_new_user_form_widgets.dart';

/// Vendor form sections 02 (Visual Identity), 03 (Basic Store Info),
/// 04 (Contact & Location).
class AddNewUserStoreInfoSection extends StatelessWidget {
  const AddNewUserStoreInfoSection({
    super.key,
    required this.vendorControllers,
    this.logoFile,
    required this.onPickLogo,
  });

  final List<TextEditingController> vendorControllers;

  /// Locally-picked logo (held by the screen); null shows the placeholder.
  final XFile? logoFile;

  /// Opens the file picker (handled by the screen, which keeps the previous
  /// logo if picking fails — FR-031).
  final VoidCallback onPickLogo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AddNewUserSectionTitle(number: '02', title: 'Visual Identity'),
        Gap(16.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(32.w),
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(30.r),
          ),
          child: Row(
            children: [
              Container(
                width: 100.w,
                height: 100.w,
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFF6C7A1),
                ),
                // Preview the picked logo (web blob URL); fall back to the
                // storefront placeholder before a logo is selected or on error.
                child: logoFile != null
                    ? Image.network(
                        logoFile!.path,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.storefront,
                          color: Colors.white,
                          size: 40.sp,
                        ),
                      )
                    : Icon(Icons.storefront, color: Colors.white, size: 40.sp),
              ),
              Gap(24.w),
              Text(
                'Recommended: 400x400pix, JPG or PNG',
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 16.sp,
                  fontWeight: FontWeightHelper.medium,
                  color: AppColors.greyBlueColor,
                ),
              ),
              const Spacer(),
              AppTextButton(
                text: 'add_user.upload_logo'.tr(),
                onPressed: onPickLogo,
                borderRadius: 15.r,
                buttonMinSize: const Size(0, 0),
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                textStyle: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 18.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        Gap(32.h),
        const Divider(color: AppColors.offWhiteColor),
        Gap(32.h),

        AddNewUserSectionTitle(number: '03', title: 'Basic Store Information'),
        Gap(16.h),
        Row(
          children: [
            Expanded(
              child: AddNewUserFormField(
                label: 'Store Name (English)',
                hint: 'e.g., StyleHub Official',
                controller: vendorControllers[2],
                prefixIcon: Icons.store_outlined,
                validator: (v) =>
                    AddUserFieldValidators.required(v, 'Store name (English)'),
              ),
            ),
            Gap(24.w),
            Expanded(
              child: AddNewUserFormField(
                label: 'Store Name (Arabic)',
                hint: 'e.g., ستايل هَب',
                controller: vendorControllers[12],
                prefixIcon: Icons.store_outlined,
                validator: (v) =>
                    AddUserFieldValidators.required(v, 'Store name (Arabic)'),
              ),
            ),
          ],
        ),
        Gap(16.h),
        Row(
          children: [
            Expanded(
              child: AddNewUserFormField(
                label: 'Social Link / Location Link...',
                hint: 'e.g., https://instagram.com/stylehub',
                controller: vendorControllers[1],
                // Optional, but the contract requires socialLinks[].url to be a
                // valid URL when present.
                validator: AddUserFieldValidators.optionalUrl,
              ),
            ),
            Gap(24.w),
            const Expanded(child: SizedBox()),
          ],
        ),
        Gap(16.h),
        AddNewUserFormField(
          label: 'Store Description (English)',
          hint: 'Describe your store',
          controller: vendorControllers[3],
          maxLines: 3,
          validator: (v) =>
              AddUserFieldValidators.required(v, 'Store description (English)'),
        ),
        Gap(16.h),
        AddNewUserFormField(
          label: 'Store Description (Arabic)',
          hint: 'صف متجرك',
          controller: vendorControllers[13],
          maxLines: 3,
          validator: (v) =>
              AddUserFieldValidators.required(v, 'Store description (Arabic)'),
        ),
        Gap(32.h),
        const Divider(color: AppColors.offWhiteColor),
        Gap(32.h),

        AddNewUserSectionTitle(number: '04', title: 'Contact & Location'),
        Gap(16.h),
        Row(
          children: [
            Expanded(
              child: AddNewUserFormField(
                label: 'Phone number',
                hint: '+1 (555) 000-0000',
                controller: vendorControllers[5],
                prefixIcon: Icons.phone_outlined,
              ),
            ),
            Gap(24.w),
            Expanded(
              child: AddNewUserFormField(
                label: 'Email Adress',
                hint: 'e.g. john@company.com',
                controller: vendorControllers[4],
                prefixIcon: Icons.email_outlined,
                // Optional contact.email — validate format only when provided.
                validator: AddUserFieldValidators.optionalEmail,
              ),
            ),
          ],
        ),
        Gap(16.h),
        AddNewUserFormField(
          label: 'Store Address / Location',
          hint: 'eg.123 Fashion Ave, New York, NY 10001',
          controller: vendorControllers[6],
        ),
        Gap(16.h),
        AddNewUserFormField(
          label: 'Google Maps Link',
          hint: 'e.g. https://maps.google.com/...',
          controller: vendorControllers[10],
          // Optional, but if filled it must be a valid URL.
          validator: AddUserFieldValidators.optionalUrl,
        ),
        Gap(16.h),
        AddNewUserFormField(
          label: 'Customer support contact',
          hint: '+1 (555) 000-0000',
          controller: vendorControllers[11],
        ),
      ],
    );
  }
}
