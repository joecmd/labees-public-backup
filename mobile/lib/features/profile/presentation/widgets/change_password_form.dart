import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees/features/profile/presentation/widgets/edit_profile_field.dart';

class ChangePasswordForm extends StatelessWidget {
  const ChangePasswordForm({super.key});

  @override
  Widget build(BuildContext context) {
    return Form(
      key: context.read<ProfileCubit>().changePasswordFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr(LocaleKeys.profile_editProfile_changePassword),
            style: TextStyles.cairo20DarkBlueBold,
          ),
          Gap(8.h),
          EditProfileField(
            controller: context.read<ProfileCubit>().currentPasswordController,
            title: context.tr(LocaleKeys.profile_editProfile_changePassword),
            validator: (value) {
              if ((value == null || value.isEmpty) &&
                  context
                      .read<ProfileCubit>()
                      .newPasswordController
                      .text
                      .isNotEmpty) {
                return "";
              }
              return null;
            },
          ),
          Gap(8.h),
          EditProfileField(
            controller: context.read<ProfileCubit>().newPasswordController,
            title: context.tr(LocaleKeys.profile_editProfile_newPassword),
            validator: (value) {
              if ((value == null || value.isEmpty) &&
                  context
                      .read<ProfileCubit>()
                      .currentPasswordController
                      .text
                      .isNotEmpty) {
                return "";
              }
              return null;
            },
          ),
          Gap(8.h),
          EditProfileField(
            controller: context.read<ProfileCubit>().confirmPasswordController,
            title: context.tr(
              LocaleKeys.profile_editProfile_confirmNewPassword,
            ),
            validator: (value) {
              if ((value == null || value.isEmpty) &&
                  context
                      .read<ProfileCubit>()
                      .newPasswordController
                      .text
                      .isNotEmpty) {
                return context.tr(LocaleKeys.profile_editProfile_confirmPasswordError);
              } else if (value !=
                      context.read<ProfileCubit>().newPasswordController.text &&
                  context
                      .read<ProfileCubit>()
                      .newPasswordController
                      .text
                      .isNotEmpty) {
                return context.tr(LocaleKeys.profile_editProfile_passwordMismatch);
              }
              return null;
            },
          ),

          Gap(16.h),
          AppTextButton(
            text: context.tr(LocaleKeys.profile_editProfile_changePassword),
            onPressed: () {
              _validateAndChangePassword(context);
            },
            textStyle: TextStyles.cairo14WhiteBold,
            borderRadius: 50,
            buttonMinSize: Size(double.maxFinite, 44.h),
          ),
        ],
      ),
    );
  }

  bool _changeHappenedToPasswordData(BuildContext context) {
    final profileCubit = context.read<ProfileCubit>();
    return profileCubit.currentPasswordController.text.isNotEmpty ||
        profileCubit.newPasswordController.text.isNotEmpty ||
        profileCubit.confirmPasswordController.text.isNotEmpty;
  }

  void _validateAndChangePassword(BuildContext context) {
    if (context
            .read<ProfileCubit>()
            .changePasswordFormKey
            .currentState!
            .validate() &&
        _changeHappenedToPasswordData(context)) {
      context.read<ProfileCubit>().changePassword();
    }
  }
}
