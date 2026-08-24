import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:labees_dashboard/features/auth/presentation/cubits/auth_state.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/login_screen.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:labees_dashboard/features/auth/presentation/widgets/auth_card_header.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

/// Reset Password screen — phone number entry to initiate password reset flow.
class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  /// Constitution §III: route path constant.
  static const String routePath = '/login/reset-password';

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (_, curr) =>
          curr.whenOrNull(
            resetPasswordSuccess: () => true,
            resetPasswordError: (_) => true,
          ) ??
          false,
      buildWhen: (prev, curr) => curr.maybeWhen(
        resetPasswordLoading: () => true,
        resetPasswordSuccess: () => true,
        resetPasswordError: (_) => true,
        orElse: () => prev != curr,
      ),
      listener: (context, state) {
        state.whenOrNull(
          resetPasswordSuccess: () {
            context.push(
              OtpVerificationScreen.routePath,
              extra: OtpOrigin.resetPassword,
            );
          },
          resetPasswordError: (message) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(message)),
            );
          },
        );
      },
      builder: (context, state) {
        final cubit = context.read<AuthCubit>();
        final isLoading = state.maybeWhen(
          resetPasswordLoading: () => true,
          orElse: () => false,
        );

        return Scaffold(
          backgroundColor: AppColors.whiteColor,
          body: Center(
            child: SingleChildScrollView(
              child: Center(
                child: Container(
                  constraints: BoxConstraints(maxWidth: 597.w),
                  margin: EdgeInsets.symmetric(vertical: 40.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 40,
                        spreadRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── Card Header ──────────────────────────────────
                      const AuthCardHeader(),

                      // ── Card Body ────────────────────────────────────
                      Padding(
                        padding: EdgeInsets.fromLTRB(49.w, 29.h, 49.w, 40.h),
                        child: Form(
                          key: cubit.resetPasswordFormKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // ── Title ────────────────────────────────
                              Text(
                                'Reset password',
                                style: TextStyles.changa35DarkBlueBold,
                                textAlign: TextAlign.center,
                              ),
                              Gap(12.h),

                              // ── Subtitle ─────────────────────────────
                              Text(
                                'Please enter your phone number to receive a verification code',
                                style: TextStyles.cairo16GreyBlueRegular,
                                textAlign: TextAlign.center,
                              ),
                              Gap(24.h),

                              // ── Phone Number field ────────────────────
                              AppTextFormField(
                                key: const Key('reset_phone_field'),
                                controller: cubit.resetEmailController,
                                hintText: 'Phone Number*',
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
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.done,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter your phone number';
                                  }
                                  return null;
                                },
                              ),
                              Gap(24.h),

                              // ── Reset Password CTA ────────────────────
                              AppTextButton(
                                key: const Key('reset_password_submit_button'),
                                text: 'Reset password',
                                textStyle: TextStyles.changa25WhiteBold,
                                backgroundColor: AppColors.mainDarkBlueColor,
                                buttonMinSize: Size(double.infinity, 60.h),
                                isLoading: isLoading,
                                onPressed: isLoading
                                    ? null
                                    : () => _submitResetPassword(cubit),
                              ),
                              Gap(20.h),

                              // ── Already have account? ─────────────────
                              Center(
                                child: RichText(
                                  textAlign: TextAlign.center,
                                  text: TextSpan(
                                    style: TextStyle(
                                      fontFamily: FontFamilyHelper.cairo,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeightHelper.semiBold,
                                      color: AppColors.mainDarkBlueColor,
                                    ),
                                    children: [
                                      const TextSpan(
                                        text: 'Already have an account? ',
                                      ),
                                      TextSpan(
                                        text: 'Sign In',
                                        style: TextStyle(
                                          fontFamily: FontFamilyHelper.cairo,
                                          fontSize: 16.sp,
                                          fontWeight: FontWeightHelper.semiBold,
                                          color: AppColors.greyBlueColor,
                                        ),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () =>
                                              context.go(LoginScreen.routePath),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _submitResetPassword(AuthCubit cubit) {
    if (cubit.resetPasswordFormKey.currentState?.validate() ?? false) {
      cubit.resetPasswordSubmit();
    }
  }
}
