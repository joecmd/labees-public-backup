import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/features/profile/data/models/change_password_request_model.dart';
import 'package:labees_dashboard/features/profile/data/models/update_profile_request_model.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_state.dart';
import 'package:labees_dashboard/features/profile/presentation/widgets/edit_profile_field.dart';

/// "Profile Information" section — Full Name (editable), Email (read-only), Phone Number (editable).
class ProfileInformationSection extends StatelessWidget {
  const ProfileInformationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: 'Profile Information'),
        Gap(8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: SizedBox(
            width: 480.w,
            child: BlocBuilder<ProfileCubit, ProfileState>(
              buildWhen: (_, curr) =>
                  curr is ProfileFetchLoading ||
                  curr is ProfileFetchSuccess ||
                  curr is ProfileFetchError,
              builder: (context, state) {
                return Column(
                  children: [
                    // FR-031: 'Name' → 'Full Name' to match fullName API field
                    EditProfileField(
                      label: 'Full Name',
                      hintText: 'Enter full name',
                      fieldHeight: 56,
                      controller: cubit.fullNameController,
                    ),
                    Gap(16.h),
                    // Email is not updatable via API — shown read-only
                    EditProfileField(
                      label: 'Email',
                      hintText: 'Email address',
                      fieldHeight: 56,
                      readOnly: true,
                      controller: TextEditingController(
                        text: state.maybeWhen(
                          orElse: () => '',
                          profileSuccess: (p) => p.email,
                          updateSuccess: (p) => p.email,
                        ),
                      ),
                    ),
                    Gap(16.h),
                    // FR-031: 'Phone' → 'Phone Number' to match phoneNumber API field
                    EditProfileField(
                      label: 'Phone Number',
                      hintText: 'Enter phone number',
                      fieldHeight: 56,
                      controller: cubit.phoneController,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        Gap(16.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: BlocBuilder<ProfileCubit, ProfileState>(
            buildWhen: (_, curr) =>
                curr is ProfileUpdateLoading ||
                curr is ProfileUpdateSuccess ||
                curr is ProfileUpdateError,
            builder: (context, state) {
              final isLoading = state.maybeWhen(
                orElse: () => false,
                updateLoading: () => true,
              );
              return AppTextButton(
                text: isLoading ? 'Saving…' : 'Save Profile',
                onPressed: isLoading
                    ? null
                    : () => context.read<ProfileCubit>().updateProfile(
                          UpdateProfileRequestModel(
                            fullName: cubit.fullNameController.text.trim(),
                            phoneNumber: cubit.phoneController.text.trim(),
                          ),
                        ),
                borderRadius: 8.r,
                buttonMinSize: const Size(0, 0),
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 16.h,
                ),
                textStyle: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 14.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: Colors.white,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// "Change Password" section — Current, New, Confirm + button.
class ChangePasswordSection extends StatelessWidget {
  const ChangePasswordSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: 'Change Password'),
        Gap(8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: SizedBox(
            width: 480.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EditProfileField(
                  label: 'Current Password',
                  hintText: 'Enter current password',
                  isObscure: true,
                  fieldHeight: 56,
                  controller: cubit.currentPasswordController,
                ),
                Gap(16.h),
                EditProfileField(
                  label: 'New Password',
                  hintText: 'Enter new password',
                  isObscure: true,
                  fieldHeight: 56,
                  controller: cubit.newPasswordController,
                ),
                Gap(16.h),
                EditProfileField(
                  label: 'Confirm New Password',
                  hintText: 'Confirm new password',
                  isObscure: true,
                  fieldHeight: 56,
                  controller: cubit.confirmPasswordController,
                ),
                Gap(24.h),
                BlocBuilder<ProfileCubit, ProfileState>(
                  buildWhen: (_, curr) =>
                      curr is ProfileChangePasswordLoading ||
                      curr is ProfileChangePasswordSuccess ||
                      curr is ProfileChangePasswordError,
                  builder: (context, state) {
                    final isLoading = state.maybeWhen(
                      orElse: () => false,
                      changePasswordLoading: () => true,
                    );
                    return AppTextButton(
                      text: isLoading ? 'Changing…' : 'Change Password',
                      onPressed: isLoading
                          ? null
                          : () {
                              final current =
                                  cubit.currentPasswordController.text.trim();
                              final newPass =
                                  cubit.newPasswordController.text.trim();
                              if (current.isEmpty || newPass.isEmpty) return;
                              context.read<ProfileCubit>().changePassword(
                                    ChangePasswordRequestModel(
                                      currentPassword: current,
                                      newPassword: newPass,
                                    ),
                                  );
                            },
                      borderRadius: 8.r,
                      buttonMinSize: const Size(0, 0),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 16.h,
                      ),
                      textStyle: TextStyle(
                        fontFamily: FontFamilyHelper.cairo,
                        fontSize: 14.sp,
                        fontWeight: FontWeightHelper.bold,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// "Manage Addresses" section — commented out: no API equivalent in ProfileUserModel (U2).
// TODO(#issue): Manage Addresses has no endpoint in the profile API — restore when backend exposes address management.
// class ManageAddressesSection extends StatelessWidget {
//   const ManageAddressesSection({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _SectionHeader(title: 'Manage Addresses'),
//         Gap(4.h),
//         Container(
//           padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(
//                     'Brand Address',
//                     style: TextStyle(
//                       fontFamily: FontFamilyHelper.cairo,
//                       fontSize: 16.sp,
//                       fontWeight: FontWeightHelper.medium,
//                       color: AppColors.mainDarkBlueColor,
//                     ),
//                   ),
//                   Gap(2.h),
//                   Text(
//                     '123 Maple Street, Anytown, CA 91234',
//                     style: TextStyle(
//                       fontFamily: FontFamilyHelper.cairo,
//                       fontSize: 14.sp,
//                       fontWeight: FontWeightHelper.regular,
//                       color: AppColors.greyBlueColor,
//                     ),
//                   ),
//                 ],
//               ),
//               AppTextButton(
//                 text: 'Edit',
//                 onPressed: () {},
//                 backgroundColor: AppColors.whiteColor,
//                 borderRadius: 8.r,
//                 buttonMinSize: Size(0, 0),
//                 padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
//                 textStyle: TextStyle(
//                   fontFamily: FontFamilyHelper.cairo,
//                   fontSize: 14.sp,
//                   fontWeight: FontWeightHelper.medium,
//                   color: AppColors.mainDarkBlueColor,
//                 ),
//               ),
//             ],
//           ),
//         ),
//         Gap(12.h),
//         Padding(
//           padding: EdgeInsets.symmetric(horizontal: 16.w),
//           child: AppTextButton(
//             text: 'Add New Address',
//             onPressed: () {},
//             backgroundColor: AppColors.whiteColor,
//             borderRadius: 8.r,
//             buttonMinSize: Size(0, 0),
//             padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
//             textStyle: TextStyle(
//               fontFamily: FontFamilyHelper.cairo,
//               fontSize: 14.sp,
//               fontWeight: FontWeightHelper.bold,
//               color: AppColors.mainDarkBlueColor,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

/// "Delete Account" section.
class DeleteAccountSection extends StatelessWidget {
  const DeleteAccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: 'Delete Account'),
        Padding(
          padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 12.h),
          child: Text(
            'Deleting your account is permanent and cannot be undone. All your data will be erased.',
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 16.sp,
              fontWeight: FontWeightHelper.regular,
              color: AppColors.mainDarkBlueColor,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: AppTextButton(
            text: 'Delete Account',
            onPressed: () {},
            backgroundColor: Colors.transparent,
            borderRadius: 8.r,
            buttonMinSize: Size(84.w, 40.h),
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            textStyle: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 14.sp,
              fontWeight: FontWeightHelper.bold,
              color: AppColors.redColor,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Shared helpers ───────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 16.h, bottom: 8.h),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 18.sp,
          fontWeight: FontWeightHelper.bold,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
    );
  }
}
