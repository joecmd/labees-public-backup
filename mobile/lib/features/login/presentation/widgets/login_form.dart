import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/app_regex.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/widgets/app_text_form_field.dart';
import 'package:labees/features/login/presentation/cubit/login_cubit.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  late GlobalKey<FormState> formKey;
  late TextEditingController emailController;
  late TextEditingController passwordController;
  bool isObscureText = true;

  @override
  void initState() {
    super.initState();
    formKey = context.read<LoginCubit>().loginFormKey;
    emailController = context.read<LoginCubit>().loginEmailController;
    passwordController = context.read<LoginCubit>().loginPasswordController;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          AppTextFormField(
            controller: emailController,
            hintText: context.tr(LocaleKeys.auth_email),
            preffixIcon: Icons.mail_outline,
            validator: (value) {
              if (value == null || !AppRegex.isEmailValid(value)) {
                return context.tr(LocaleKeys.auth_emailErrorMessage);
              }
              return null;
            },
          ),
          Gap(36.h),
          AppTextFormField(
            controller: passwordController,
            hintText: context.tr(LocaleKeys.auth_password),
            preffixIcon: Icons.lock_outline,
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
            isObscure: isObscureText,
            validator: (value) {
              if (value == null || !AppRegex.isPasswordValid(value)) {
                return context.tr(LocaleKeys.auth_passwordErrorMessage);
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}
