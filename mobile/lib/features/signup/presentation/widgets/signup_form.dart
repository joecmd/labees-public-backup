import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/app_regex.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/widgets/app_text_form_field.dart';
import 'package:labees/features/signup/presentation/cubits/signup_cubit.dart';

class SignupForm extends StatefulWidget {
  const SignupForm({super.key});

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  bool isObscureText = true;
  bool isConfirmObscureText = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppTextFormField(
          controller: context.read<SignupCubit>().firstNameController,
          suffixIcon: Icons.person_outline,
          hintText: context.tr(LocaleKeys.auth_firstName),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return context.tr(LocaleKeys.auth_fullNameErrorMessage);
            }
            return null;
          },
        ),
        Gap(16.h),
        AppTextFormField(
          controller: context.read<SignupCubit>().lastNameController,
          suffixIcon: Icons.person_outline,
          hintText: context.tr(LocaleKeys.auth_lastName),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return context.tr(LocaleKeys.auth_fullNameErrorMessage);
            }
            return null;
          },
        ),
        Gap(16.h),
        AppTextFormField(
          controller: context.read<SignupCubit>().signupEmailController,
          suffixIcon: Icons.email_outlined,
          hintText: context.tr(LocaleKeys.auth_email),
          validator: (value) {
            if (value == null || !AppRegex.isEmailValid(value)) {
              return context.tr(LocaleKeys.auth_emailErrorMessage);
            }
            return null;
          },
        ),
        Gap(16.h),
        AppTextFormField(
          controller: context.read<SignupCubit>().signupPasswordController,
          preffixIcon: Icons.lock_outline,
          isObscure: isObscureText,
          suffixWidget: GestureDetector(
            onTap: () {
              setState(() {
                isObscureText = !isObscureText;
              });
            },
            child: Icon(
              isObscureText
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 24.sp,
              color: AppColors.mainDarkBlueColor,
            ),
          ),
          hintText: context.tr(LocaleKeys.auth_password),
          validator: (value) {
            if (value == null || !AppRegex.isPasswordValid(value)) {
              return context.tr(LocaleKeys.auth_passwordErrorMessage);
            }
            return null;
          },
        ),
        Gap(16.h),
        AppTextFormField(
          controller: context.read<SignupCubit>().confirmPasswordController,
          preffixIcon: Icons.lock_outline,
          isObscure: isConfirmObscureText,
          suffixWidget: GestureDetector(
            onTap: () {
              setState(() {
                isConfirmObscureText = !isConfirmObscureText;
              });
            },
            child: Icon(
              isConfirmObscureText
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 24.sp,
              color: AppColors.mainDarkBlueColor,
            ),
          ),
          hintText: context.tr(LocaleKeys.auth_confirmPassword),
          validator: (value) {
            if (value == null ||
                value !=
                    context.read<SignupCubit>().signupPasswordController.text) {
              return context.tr(LocaleKeys.auth_confirmPasswordErrorMessage);
            }
            return null;
          },
        ),
      ],
    );
  }
}
