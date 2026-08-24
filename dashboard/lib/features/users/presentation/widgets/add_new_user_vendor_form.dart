import 'package:cross_file/cross_file.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/helpers/field_validators.dart';
import 'package:labees_dashboard/core/localization/locale_keys.g.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_cubit.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_state.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/add_new_user_form_widgets.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/add_new_user_security_section.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/add_new_user_store_info_section.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/add_new_user_store_sections_widget.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/add_new_user_vendor_info_section.dart';

class AddNewUserVendorForm extends StatelessWidget {
  const AddNewUserVendorForm({
    super.key,
    required this.formKey,
    required this.fullNameController,
    required this.emailController,
    required this.phoneController,
    required this.dobController,
    required this.selectedGender,
    required this.onGenderChanged,
    required this.selectedPlan,
    required this.onPlanChanged,
    required this.vendorControllers,
    required this.passwordController,
    required this.onCategoryIdsChanged,
    required this.showBrandRetry,
    required this.onBrandRetry,
    required this.logoFile,
    required this.onPickLogo,
    required this.onSubmit,
    required this.onCancel,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController fullNameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController dobController;
  final Gender? selectedGender;
  final ValueChanged<String?> onGenderChanged;
  final CommissionPlan? selectedPlan;
  final ValueChanged<CommissionPlan?> onPlanChanged;
  final List<TextEditingController> vendorControllers;
  final TextEditingController passwordController;
  final ValueChanged<List<String>> onCategoryIdsChanged;
  final bool showBrandRetry;
  final VoidCallback onBrandRetry;
  final XFile? logoFile;
  final VoidCallback onPickLogo;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 4,
              spreadRadius: 2,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.r),
                  topRight: Radius.circular(20.r),
                ),
              ),
              padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 24.h),
              child: const AddNewUserStepperRow(
                steps: [
                  'VENDOR INFO',
                  'visual identity',
                  'Basic Store Information',
                  'Contact & Location',
                  'Store sections',
                  'SECURITY',
                ],
                activeIndex: 5,
              ),
            ),
            Gap(40.h),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AddNewUserVendorInfoSection(
                    fullNameController: fullNameController,
                    emailController: emailController,
                    phoneController: phoneController,
                    selectedGender: selectedGender,
                    onGenderChanged: onGenderChanged,
                    selectedPlan: selectedPlan,
                    onPlanChanged: onPlanChanged,
                    dobController: dobController,
                  ),
                  Gap(32.h),
                  const Divider(color: AppColors.offWhiteColor),
                  Gap(32.h),

                  AddNewUserStoreInfoSection(
                    vendorControllers: vendorControllers,
                    logoFile: logoFile,
                    onPickLogo: onPickLogo,
                  ),
                  Gap(32.h),
                  const Divider(color: AppColors.offWhiteColor),
                  Gap(32.h),

                  AddNewUserStoreSectionsWidget(
                    onChanged: onCategoryIdsChanged,
                  ),
                  Gap(32.h),
                  const Divider(color: AppColors.offWhiteColor),
                  Gap(32.h),

                  if (showBrandRetry) ...[
                    AppTextButton(
                      text: LocaleKeys.add_user_brand_retry.tr(),
                      onPressed: onBrandRetry,
                      borderRadius: 10.r,
                      buttonMinSize: Size(double.infinity, 0),
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      textStyle: TextStyle(
                        fontFamily: FontFamilyHelper.cairo,
                        fontSize: 15.sp,
                        fontWeight: FontWeightHelper.bold,
                        color: Colors.white,
                      ),
                    ),
                    Gap(12.h),
                  ],

                  BlocBuilder<UsersCubit, UsersState>(
                    buildWhen: (_, curr) => curr.maybeWhen(
                      createVendorWithBrandLoading: () => true,
                      createVendorWithBrandSuccess: () => true,
                      createVendorError: (_) => true,
                      createBrandError: (_) => true,
                      orElse: () => false,
                    ),
                    builder: (context, state) {
                      final isLoading = state.maybeWhen(
                        createVendorWithBrandLoading: () => true,
                        orElse: () => false,
                      );
                      return AddNewUserSecuritySection(
                        sectionNumber: '06',
                        submitLabel: 'Create Vendor Account',
                        passwordController: passwordController,
                        passwordValidator: AddUserFieldValidators.password,
                        onCancel: onCancel,
                        onSubmit: onSubmit,
                        isLoading: isLoading,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
