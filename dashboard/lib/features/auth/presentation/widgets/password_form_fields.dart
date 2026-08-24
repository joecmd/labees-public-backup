import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';

/// Reusable password + confirm-password field pair.
///
/// Password visibility state (`_obscurePassword`, `_obscureConfirm`) is owned
/// here via [StatefulWidget]/[setState] — not via Cubit (constitution §VII-3).
///
/// Used by [CreateAccountScreen] and [NewPasswordScreen].
class PasswordFormFields extends StatefulWidget {
  const PasswordFormFields({
    super.key,
    required this.passwordController,
    required this.confirmPasswordController,
    this.showConfirmPassword = true,
  });

  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;

  /// When false, the Confirm Password field is hidden (e.g. if only one field is needed).
  final bool showConfirmPassword;

  @override
  State<PasswordFormFields> createState() => _PasswordFormFieldsState();
}

class _PasswordFormFieldsState extends State<PasswordFormFields> {
  // Owned here — never exposed to parent or Cubit (§VII-3).
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Password field ──────────────────────────────────────────────────
        AppTextFormField(
          key: const Key('password_field'),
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
          textInputAction: widget.showConfirmPassword
              ? TextInputAction.next
              : TextInputAction.done,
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
            if (value.length < 8) {
              return 'Password must be at least 8 characters';
            }
            return null;
          },
        ),

        if (widget.showConfirmPassword) ...[
          Gap(18.h),

          // ── Confirm Password field ──────────────────────────────────────
          AppTextFormField(
            key: const Key('confirm_password_field'),
            controller: widget.confirmPasswordController,
            hintText: 'Confirm Password*',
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
            isObscure: _obscureConfirm,
            textInputAction: TextInputAction.done,
            suffixWidget: IconButton(
              icon: Icon(
                _obscureConfirm
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.greyColor,
                size: 20.sp,
              ),
              onPressed: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please confirm your password';
              }
              if (value != widget.passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),
        ],
      ],
    );
  }
}
