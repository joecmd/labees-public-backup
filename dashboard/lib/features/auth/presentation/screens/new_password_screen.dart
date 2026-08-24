import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:labees_dashboard/features/auth/presentation/cubits/auth_state.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/login_screen.dart';
import 'package:labees_dashboard/features/auth/presentation/widgets/auth_card_header.dart';
import 'package:labees_dashboard/features/auth/presentation/widgets/password_form_fields.dart';

/// New Password screen — final step of the password reset flow.
///
/// On success: navigate to Login screen (back-stack cleared via go()).
class NewPasswordScreen extends StatelessWidget {
  const NewPasswordScreen({super.key});

  /// Constitution §III: route path constant.
  static const String routePath = '/login/new-password';

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (_, curr) =>
          curr.whenOrNull(
            newPasswordSuccess: () => true,
            newPasswordError: (_) => true,
          ) ??
          false,
      buildWhen: (prev, curr) => curr.maybeWhen(
        newPasswordLoading: () => true,
        newPasswordSuccess: () => true,
        newPasswordError: (_) => true,
        orElse: () => prev != curr,
      ),
      listener: (context, state) {
        state.whenOrNull(
          newPasswordSuccess: () {
            context.go(LoginScreen.routePath);
          },
          newPasswordError: (message) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(message)),
            );
          },
        );
      },
      builder: (context, state) {
        final cubit = context.read<AuthCubit>();
        final isLoading = state.maybeWhen(
          newPasswordLoading: () => true,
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
                          key: cubit.newPasswordFormKey,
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
                                'Please enter a new password below to restore access to your account',
                                style: TextStyles.cairo16GreyBlueRegular,
                                textAlign: TextAlign.center,
                              ),
                              Gap(24.h),

                              // ── Password + Confirm Password ───────────
                              PasswordFormFields(
                                passwordController:
                                    cubit.newPasswordController,
                                confirmPasswordController:
                                    cubit.newConfirmPasswordController,
                              ),
                              Gap(24.h),

                              // ── Reset Password CTA ────────────────────
                              AppTextButton(
                                key: const Key('new_password_submit_button'),
                                text: 'Reset password',
                                textStyle: TextStyles.changa25WhiteBold,
                                backgroundColor: AppColors.mainDarkBlueColor,
                                buttonMinSize: Size(double.infinity, 60.h),
                                isLoading: isLoading,
                                onPressed: isLoading
                                    ? null
                                    : () => _submitNewPassword(cubit),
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

  void _submitNewPassword(AuthCubit cubit) {
    if (cubit.newPasswordFormKey.currentState?.validate() ?? false) {
      cubit.newPasswordSubmit();
    }
  }
}
