import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/helpers/app_dialogs.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/helpers/field_validators.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/gender_toggle.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_cubit.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_state.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/add_new_user_form_widgets.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/add_new_user_security_section.dart';

class AddNewUserCustomerForm extends StatelessWidget {
  const AddNewUserCustomerForm({
    super.key,
    required this.formKey,
    required this.customerControllers,
    required this.selectedGender,
    required this.onGenderChanged,
    required this.onSubmit,
    required this.onCancel,
  });

  final GlobalKey<FormState> formKey;
  final List<TextEditingController> customerControllers;
  final Gender? selectedGender;
  final ValueChanged<Gender?> onGenderChanged;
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
              padding: EdgeInsets.symmetric(horizontal: 132.w, vertical: 24.h),
              child: const AddNewUserStepperRow(
                steps: ['BASIC INFO', 'SECURITY'],
                activeIndex: 1,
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
                  AddNewUserSectionTitle(
                    number: '01',
                    title: 'Basic Information',
                  ),
                  Gap(16.h),
                  AddNewUserFormField(
                    label: 'Full Name',
                    hint: 'eg. John Smith',
                    controller: customerControllers[0],
                    validator: (v) =>
                        AddUserFieldValidators.name(v, 'Full name'),
                  ),
                  Gap(16.h),
                  Row(
                    children: [
                      Expanded(
                        child: AddNewUserFormField(
                          label: 'Email Address',
                          hint: 'e.g. john@company.com',
                          controller: customerControllers[1],
                          prefixIcon: Icons.email_outlined,
                          validator: AddUserFieldValidators.email,
                        ),
                      ),
                      Gap(24.w),
                      Expanded(
                        child: AddNewUserFormField(
                          label: 'Phone Number',
                          hint: '+1 (555) 000-0000',
                          controller: customerControllers[2],
                          prefixIcon: Icons.phone_outlined,
                          validator: AddUserFieldValidators.phone,
                        ),
                      ),
                    ],
                  ),
                  Gap(16.h),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "What's Your Gender ?",
                              style: TextStyle(
                                fontFamily: FontFamilyHelper.cairo,
                                fontSize: 14.sp,
                                fontWeight: FontWeightHelper.bold,
                                color: AppColors.mainDarkBlueColor,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            // T026: reuse the same gender dropdown as the vendor
                            // form (no overflow on narrow columns).
                            GenderDropdownField(
                              selected: selectedGender,
                              onSelected: onGenderChanged,
                            ),
                          ],
                        ),
                      ),
                      Gap(24.w),
                      Expanded(
                        child: AddNewUserFormField(
                          label: 'Date of Birth',
                          hint: 'e.g. 1990-01-15',
                          controller: customerControllers[5],
                          suffixIcon: Icons.calendar_today_outlined,
                          // T025: app-themed, manually-selected date picker
                          // matching the vendor flow.
                          readOnly: true,
                          onTap: () async {
                            final picked =
                                await AppDialogs.showThemedDatePicker(
                                  context,
                                  initialDate: DateTime(1990, 1, 1),
                                  firstDate: DateTime(1900),
                                  lastDate: DateTime.now().subtract(
                                    const Duration(days: 365 * 18),
                                  ),
                                );
                            if (picked != null) {
                              customerControllers[5].text =
                                  '${picked.year.toString().padLeft(4, '0')}-'
                                  '${picked.month.toString().padLeft(2, '0')}-'
                                  '${picked.day.toString().padLeft(2, '0')}';
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  Gap(32.h),
                  const Divider(color: AppColors.offWhiteColor),
                  Gap(32.h),
                  BlocBuilder<UsersCubit, UsersState>(
                    buildWhen: (_, curr) => curr.maybeWhen(
                      createUserLoading: () => true,
                      createUserSuccess: () => true,
                      createUserError: (_) => true,
                      orElse: () => false,
                    ),
                    builder: (context, state) {
                      final isLoading = state.maybeWhen(
                        createUserLoading: () => true,
                        orElse: () => false,
                      );
                      return AddNewUserSecuritySection(
                        sectionNumber: '02',
                        submitLabel: 'Create Customer User',
                        passwordController: customerControllers[4],
                        passwordValidator: AddUserFieldValidators.password,
                        showInviteEmail: true,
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
