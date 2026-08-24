import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:labees_dashboard/features/auth/presentation/cubits/auth_state.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/login_screen.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/new_password_screen.dart';
import 'package:labees_dashboard/features/auth/presentation/widgets/auth_card_header.dart';

/// OTP Verification screen.
///
/// Receives [OtpOrigin] via constructor (router passes it from `state.extra`).
/// On success:
/// - [OtpOrigin.createAccount] → show Lottie success dialog → go to Login.
/// - [OtpOrigin.resetPassword] → push New Password screen.
class OtpVerificationScreen extends StatelessWidget {
  const OtpVerificationScreen({super.key, required this.origin});

  /// Constitution §III: route path constant.
  static const String routePath = '/login/otp-verification';

  final OtpOrigin origin;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (_, curr) =>
          curr.whenOrNull(
            otpVerificationSuccess: (_) => true,
            otpVerificationError: (_) => true,
          ) ??
          false,
      buildWhen: (prev, curr) => curr.maybeWhen(
        otpVerificationLoading: () => true,
        otpVerificationSuccess: (_) => true,
        otpVerificationError: (_) => true,
        orElse: () => prev != curr,
      ),
      listener: (context, state) {
        state.whenOrNull(
          otpVerificationSuccess: (otpOrigin) {
            if (otpOrigin == OtpOrigin.createAccount) {
              _showSuccessDialog(context);
            } else {
              context.push(NewPasswordScreen.routePath);
            }
          },
          otpVerificationError: (message) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(message)));
          },
        );
      },
      builder: (context, state) {
        final cubit = context.read<AuthCubit>();
        final isLoading = state.maybeWhen(
          otpVerificationLoading: () => true,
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
                          key: const GlobalObjectKey('otp_form'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // ── Title ────────────────────────────────
                              Text(
                                'Verification',
                                style: TextStyles.changa35DarkBlueBold,
                                textAlign: TextAlign.center,
                              ),
                              Gap(12.h),

                              // ── Subtitle ─────────────────────────────
                              Text(
                                'We have sent a code to your Phone',
                                style: TextStyles.cairo16GreyBlueRegular,
                                textAlign: TextAlign.center,
                              ),
                              Gap(24.h),

                              // ── OTP Code field ────────────────────────
                              AppTextFormField(
                                key: const Key('otp_code_field'),
                                controller: cubit.otpController,
                                hintText: 'Please enter the code',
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
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter the verification code';
                                  }
                                  return null;
                                },
                              ),
                              Gap(24.h),

                              // ── Continue CTA ──────────────────────────
                              AppTextButton(
                                key: const Key('otp_continue_button'),
                                text: 'Continue',
                                textStyle: TextStyles.changa25WhiteBold,
                                backgroundColor: AppColors.mainDarkBlueColor,
                                buttonMinSize: Size(double.infinity, 60.h),
                                isLoading: isLoading,
                                onPressed: isLoading
                                    ? null
                                    : () => _submitOtp(context, cubit),
                              ),
                              Gap(20.h),

                              // ── Resend code link ──────────────────────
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
                                        text: "Didn't receive your code? ",
                                      ),
                                      TextSpan(
                                        text: 'Resend code',
                                        style: TextStyle(
                                          fontFamily: FontFamilyHelper.cairo,
                                          fontSize: 16.sp,
                                          fontWeight: FontWeightHelper.semiBold,
                                          color: AppColors.greyBlueColor,
                                        ),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () {
                                            cubit.resendPasswordResetCode();
                                          },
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

  void _submitOtp(BuildContext context, AuthCubit cubit) {
    final formKey = const GlobalObjectKey<FormState>('otp_form').currentState;
    if (formKey?.validate() ?? false) {
      cubit.verifyOtp(origin);
    }
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_outline,
              color: AppColors.tealColor,
              size: 64.sp,
            ),
            Gap(16.h),
            Text(
              'Account Created Successfully!',
              style: TextStyles.cairo18DarkBlueBold,
              textAlign: TextAlign.center,
            ),
            Gap(8.h),
            Text(
              'You can now log in with your credentials.',
              style: TextStyles.cairo16GreyBlueRegular,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.go(LoginScreen.routePath);
            },
            child: Text('OK', style: TextStyles.cairo18DarkBlueBold),
          ),
        ],
      ),
    );
  }
}
