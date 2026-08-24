import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees/features/profile/presentation/widgets/edit_profile_field.dart';

class EditProfileForm extends StatefulWidget {
  const EditProfileForm({super.key});

  @override
  State<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<EditProfileForm> {
  late ProfileCubit profileCubit;

  @override
  void initState() {
    profileCubit = context.read<ProfileCubit>();
    profileCubit.fullNameController.text = SharedPrefHelper.user.fullName;
    profileCubit.emailController.text = SharedPrefHelper.user.email;
    profileCubit.phoneController.text = SharedPrefHelper.user.phoneNumber;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: context.read<ProfileCubit>().editProfileFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EditProfileField(
            title: context.tr(LocaleKeys.profile_editProfile_fullName),
            controller: context.read<ProfileCubit>().fullNameController,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return context.tr(LocaleKeys.profile_editProfile_nameError);
              }
              return null;
            },
          ),
          Gap(8.h),
          EditProfileField(
            title: context.tr(LocaleKeys.profile_editProfile_emailAddress),
            readOnly: true,
            controller: context.read<ProfileCubit>().emailController,
            validator: (value) {
              return null;
            },
          ),
          Gap(8.h),
          EditProfileField(
            controller: context.read<ProfileCubit>().phoneController,
            title: context.tr(LocaleKeys.profile_editProfile_phoneNumber),
            readOnly: true,
            preffixWidget: Image.asset(
              'assets/images/qatar_flag.png',
              width: 27.w,
              height: 20.h,
              fit: BoxFit.contain,
            ),
            validator: (value) {
              return null;
            },
          ),
          Gap(16.h),
          AppTextButton(
            text: context.tr(LocaleKeys.common_saveChanges),
            onPressed: () {
              _validateAndUpdateProfile(context);
            },
            textStyle: TextStyles.cairo14WhiteBold,
            borderRadius: 50,
            buttonMinSize: Size(double.maxFinite, 44.h),
          ),
        ],
      ),
    );
  }

  bool _changeHappenedToUserData() {
    return profileCubit.fullNameController.text !=
            SharedPrefHelper.user.fullName ||
        profileCubit.emailController.text != SharedPrefHelper.user.email ||
        profileCubit.phoneController.text != SharedPrefHelper.user.phoneNumber;
  }

  void _validateAndUpdateProfile(BuildContext context) {
    if (profileCubit.editProfileFormKey.currentState!.validate() &&
        _changeHappenedToUserData()) {
      profileCubit.updateProfile();
    }
  }
}
