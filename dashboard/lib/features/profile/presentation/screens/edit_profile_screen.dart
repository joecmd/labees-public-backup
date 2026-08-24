import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/localization/locale_keys.g.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_state.dart';
import 'package:labees_dashboard/features/profile/presentation/widgets/edit_profile_sections.dart';
// TODO(#006): Address section hidden — no address management in this release.
// import 'package:labees_dashboard/features/profile/presentation/widgets/manage_addresses_section.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  static const String routePath = '/vendor/edit-profile';

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileCubit>().fetchProfile();
      context.read<ProfileCubit>().loadAddresses();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (_, curr) =>
          curr is ProfileUpdateSuccess ||
          curr is ProfileUpdateError ||
          curr is ProfileChangePasswordSuccess ||
          curr is ProfileChangePasswordError ||
          curr is ProfileUploadError ||
          curr is ProfileAddressSaveSuccess ||
          curr is ProfileAddressSaveError ||
          curr is ProfileAddressDeleteSuccess ||
          curr is ProfileAddressDeleteError,
      listener: (context, state) {
        state.whenOrNull(
          updateSuccess: (_) => AppNotifications.showSuccess(
            context,
            context.tr(LocaleKeys.profile_updatedSuccessfully),
          ),
          updateError: (message) => AppNotifications.showError(
            context,
            message,
          ),
          changePasswordSuccess: () => AppNotifications.showSuccess(
            context,
            context.tr(LocaleKeys.profile_passwordChangedSuccessfully),
          ),
          changePasswordError: (message) => AppNotifications.showError(
            context,
            message,
          ),
          uploadError: (message) => AppNotifications.showError(
            context,
            context.tr(LocaleKeys.profile_avatarUploadFailed),
          ),
          addressSaveSuccess: () {
            AppNotifications.showSuccess(
              context,
              context.tr(LocaleKeys.profile_address_save_success),
            );
            context.read<ProfileCubit>().loadAddresses();
          },
          addressSaveError: (message) => AppNotifications.showError(
            context,
            message,
          ),
          addressDeleteSuccess: () {
            AppNotifications.showSuccess(
              context,
              context.tr(LocaleKeys.profile_address_delete_success),
            );
            context.read<ProfileCubit>().loadAddresses();
          },
          addressDeleteError: (message) => AppNotifications.showError(
            context,
            message,
          ),
        );
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Page header ───────────────────────────────────────────
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontFamily: FontFamilyHelper.cairo,
                        fontSize: 32.sp,
                        fontWeight: FontWeightHelper.bold,
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                    Gap(12.h),
                    SizedBox(width: double.infinity),
                    Text(
                      'Manage your account information and settings.',
                      style: TextStyle(
                        fontFamily: FontFamilyHelper.cairo,
                        fontSize: 14.sp,
                        fontWeight: FontWeightHelper.regular,
                        color: AppColors.greyBlueColor,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Profile Information ───────────────────────────────────
              const ProfileInformationSection(),
              Gap(8.h),

              // ── Change Password ────────────────────────────────────────
              const ChangePasswordSection(),
              Gap(8.h),

              // TODO(#006): Address section hidden — no address management in this release.
              // const ManageAddressesSection(),
              // Gap(24.h),
            ],
          ),
        ),
      ),
    );
  }
}
