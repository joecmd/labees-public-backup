// T017r [US1]: LoginFormFields — extracted per constitution §VIII Rule 2.
//
// Owns `_obscurePassword` local state (§VIII-Rule 2, §VII-3 — password
// visibility is simple local UI state and must not cross widget boundaries).
// All TextEditingControllers, validators, and the FormKey are owned by
// AuthCubit and passed in as constructor params so the Cubit retains full
// control over the raw values.

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/helpers/app_regex.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';

/// Grouped email + password input fields for the Login screen.
///
/// Password show/hide state (`_obscurePassword`) is owned here via
/// [StatefulWidget]/[setState] — not via Cubit (constitution §VII-3).
///
/// Usage:
/// ```dart
/// LoginFormFields(
///   emailController: cubit.emailController,
///   passwordController: cubit.loginPasswordController,
///   formKey: cubit.loginFormKey,
/// )
/// ```
class LoginFormFields extends StatefulWidget {
  const LoginFormFields({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.formKey,
    this.onSubmit,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;

  /// The [GlobalKey<FormState>] owned by [AuthCubit]; passed here so the Form
  /// wrapping these fields is keyed correctly for external validation calls.
  final GlobalKey<FormState> formKey;

  /// Optional callback fired when the user submits from the password field
  /// keyboard action (e.g. to trigger login from the screen layer).
  final VoidCallback? onSubmit;

  @override
  State<LoginFormFields> createState() => _LoginFormFieldsState();
}

class _LoginFormFieldsState extends State<LoginFormFields> {
  // Owned here — never exposed to parent or Cubit (§VII-3).
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      // AutofillGroup links the two fields as one credential so the browser
      // offers "Save password" and autofills both on the next visit.
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Email field ───────────────────────────────────────────────────
            AppTextFormField(
              key: const Key('login_email_field'),
              controller: widget.emailController,
              hintText: 'Your email*',
              hintStyle: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 18.sp,
                fontWeight: FontWeightHelper.bold,
                color: AppColors.mainDarkBlueColor,
              ),
              inputStyle: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 18.sp,
                fontWeight: FontWeightHelper.medium,
                color: AppColors.mainDarkBlueColor,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 18.h,
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [
                AutofillHints.username,
                AutofillHints.email,
              ],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your email';
                }
                if (!AppRegex.isEmailValid(value.trim())) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            Gap(18.h),

            // ── Password field ────────────────────────────────────────────────
            AppTextFormField(
              key: const Key('login_password_field'),
              controller: widget.passwordController,
              hintText: 'Password*',
              hintStyle: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 18.sp,
                fontWeight: FontWeightHelper.bold,
                color: AppColors.mainDarkBlueColor,
              ),
              inputStyle: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 18.sp,
                fontWeight: FontWeightHelper.medium,
                color: AppColors.mainDarkBlueColor,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 18.h,
              ),
              isObscure: _obscurePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: widget.onSubmit != null
                  ? (_) => widget.onSubmit!()
                  : null,
              suffixWidget: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.greyColor,
                  size: 20.sp,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }
}
