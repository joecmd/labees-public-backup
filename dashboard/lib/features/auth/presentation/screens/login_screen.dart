import 'dart:async';

// T017 [US1]: Full LoginScreen implementation.
// T018 [US1]: BlocListener wires AuthLoginSuccess(admin) → Admin Dashboard.
// T017r [US1]: Refactored per §VIII v1.11.0 decomposition rules:
//   - LoginFormFields  (§VIII-Rule 2) — email + password, owns _obscurePassword
//   - CreateAccountText (§VIII-Rule 3) — mixed TextSpan with tappable span
//   LoginScreen is now a StatelessWidget; _obscurePassword moved into LoginFormFields.
// T022 [US2]: BlocListener also routes AuthLoginSuccess(brandOwner) → Vendor Dashboard.
// T025 [US3]: Validator coverage confirmed — email + password validators live in LoginFormFields.
// T026 [US3]: Inline error banner shown on AuthLoginError; no navigation (stays on screen).
// T027 [US3]: SKIP — password visibility is owned by LoginFormFields via setState (§VII-3).

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/services/dashboard_push_service.dart';
import 'package:labees_dashboard/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:labees_dashboard/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:labees_dashboard/features/vendor/presentation/screens/vendor_dashboard_screen.dart';
import 'package:labees_dashboard/features/store/presentation/screens/edit_store_profile_screen.dart';
import 'package:labees_dashboard/features/auth/presentation/cubits/auth_state.dart';
import 'package:labees_dashboard/features/auth/presentation/widgets/login_form_fields.dart';
import 'package:labees_dashboard/features/auth/presentation/widgets/create_account_text.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/create_account_screen.dart';

/// Login screen — entry point for all authentication flows.
///
/// §VIII decomposition:
/// - [LoginFormFields]: email + password inputs (owns password-visibility state).
/// - [CreateAccountText]: "Don't have an account? Create Account" RichText.
/// - Logo, title/subtitle, Forgot Password link, Login CTA: inline (§VIII-Rule 1).
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  /// Constitution §III: route path constant.
  static const String routePath = '/login';

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      // Guard: only rebuild / listen for login-related state transitions.
      listenWhen: (prev, curr) =>
          curr.whenOrNull(loginSuccess: (_) => true, loginError: (_) => true) ??
          false,
      buildWhen: (prev, curr) => curr.maybeWhen(
        loginLoading: () => true,
        loginSuccess: (_) => true,
        loginError: (_) => true,
        orElse: () => prev != curr,
      ),
      listener: (context, state) {
        // T018: admin login → Admin Dashboard.
        // T022: vendor login → Vendor Dashboard.
        state.whenOrNull(
          loginSuccess: (role) {
            // Tell the browser the credentials were submitted successfully so
            // it offers to save the email + password for next time.
            TextInput.finishAutofillContext();
            unawaited(DashboardPushService.instance.registerAfterLogin());
            if (role == UserRole.admin) {
              context.go(AdminDashboardScreen.routePath);
            } else if (role == UserRole.brandOwner) {
              context.go(
                context.read<AuthCubit>().brandSetupRequired
                    ? EditStoreProfileScreen.routePath
                    : VendorDashboardScreen.routePath,
              );
            }
          },
        );
      },
      builder: (context, state) {
        final cubit = context.read<AuthCubit>();
        final isLoading = state.maybeWhen(
          loginLoading: () => true,
          orElse: () => false,
        );
        // T026: extract error message; null when not in loginError state.
        final errorMessage = state.whenOrNull(loginError: (msg) => msg);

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
                      // ── Card Header ─────────────────────────────────────
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 23.w,
                          vertical: 22.h,
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              AppImages.wordmarkNavy,
                              width: 139.w,
                              height: 50.h,
                              fit: BoxFit.contain,
                            ),
                            const Spacer(),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.mainDarkBlueColor,
                                border: Border.all(
                                  color: AppColors.mainDarkBlueColor,
                                ),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: InkWell(
                                onTap: () {
                                  final isArabic =
                                      context.locale.languageCode == 'ar';
                                  context.setLocale(
                                    isArabic
                                        ? const Locale('en')
                                        : const Locale('ar'),
                                  );
                                },
                                child: Text(
                                  // Show the language the tap will switch *to*.
                                  context.locale.languageCode == 'ar'
                                      ? 'English'
                                      : 'عربي',
                                  style: TextStyle(
                                    fontFamily: FontFamilyHelper.cairo,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeightHelper.bold,
                                    color: AppColors.whiteColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ── Divider ─────────────────────────────────────────
                      Divider(
                        height: 1,
                        thickness: 0.5,
                        color: AppColors.greyBlueColor.withValues(alpha: 0.4),
                      ),

                      // ── Card Body ───────────────────────────────────────
                      Padding(
                        padding: EdgeInsets.fromLTRB(49.w, 29.h, 49.w, 40.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // ── Title ────────────────────────────────────
                            Text(
                              'Login',
                              style: TextStyle(
                                fontFamily: FontFamilyHelper.changa,
                                fontSize: 35.sp,
                                fontWeight: FontWeightHelper.bold,
                                color: AppColors.mainDarkBlueColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            Gap(24.h),

                            // ── Fields (§VIII-Rule 2) ─────────────────────
                            LoginFormFields(
                              emailController: cubit.emailController,
                              passwordController: cubit.loginPasswordController,
                              formKey: cubit.loginFormKey,
                              onSubmit: isLoading
                                  ? null
                                  : () => _submitLogin(cubit),
                            ),
                            Gap(10.h),

                            // TODO(#006): Forgot Password link hidden — no reset-password flow in this release.
                            // Align(
                            //   alignment: AlignmentDirectional.centerStart,
                            //   child: TextButton(
                            //     onPressed: () {
                            //       context.push(ResetPasswordScreen.routePath);
                            //     },
                            //     style: TextButton.styleFrom(
                            //       padding: EdgeInsets.zero,
                            //       tapTargetSize:
                            //           MaterialTapTargetSize.shrinkWrap,
                            //     ),
                            //     child: Text(
                            //       'Forgot your password ?',
                            //       style: TextStyle(
                            //         fontFamily: FontFamilyHelper.cairo,
                            //         fontSize: 17.sp,
                            //         fontWeight: FontWeightHelper.medium,
                            //         color: AppColors.mainDarkBlueColor,
                            //       ),
                            //     ),
                            //   ),
                            // ),

                            // ── T026: Inline error banner ─────────────────
                            if (errorMessage != null) ...[
                              Gap(12.h),
                              Container(
                                key: const Key('login_error_banner'),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 10.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.redColor.withValues(
                                    alpha: 0.08,
                                  ),
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                    color: AppColors.redColor.withValues(
                                      alpha: 0.35,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.error_outline_rounded,
                                      color: AppColors.redColor,
                                      size: 18.sp,
                                    ),
                                    SizedBox(width: 8.w),
                                    Expanded(
                                      child: Text(
                                        errorMessage,
                                        style: TextStyles.cairo14RedBold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Gap(12.h),
                            ] else
                              Gap(24.h),

                            // ── Login CTA ─────────────────────────────────
                            AppTextButton(
                              key: const Key('login_submit_button'),
                              text: 'Login',
                              textStyle: TextStyle(
                                fontFamily: FontFamilyHelper.changa,
                                fontSize: 25.sp,
                                fontWeight: FontWeightHelper.bold,
                                color: const Color(0xFFFFFEFE),
                              ),
                              backgroundColor: AppColors.mainDarkBlueColor,
                              isLoading: isLoading,
                              onPressed: isLoading
                                  ? null
                                  : () => _submitLogin(cubit),
                            ),
                            Gap(20.h),

                            CreateAccountText(
                              onTap: () =>
                                  context.go(CreateAccountScreen.routePath),
                            ),
                            Gap(8.h),

                            // TODO(#006): Reset-password link hidden — no reset-password flow in this release.
                            // Center(
                            //   child: RichText(
                            //     textAlign: TextAlign.center,
                            //     text: TextSpan(
                            //       style: TextStyle(
                            //         fontFamily: FontFamilyHelper.cairo,
                            //         fontSize: 15.sp,
                            //         fontWeight: FontWeightHelper.semiBold,
                            //         color: AppColors.mainDarkBlueColor,
                            //       ),
                            //       children: [
                            //         const TextSpan(
                            //           text: 'Forgot your password? ',
                            //         ),
                            //         TextSpan(
                            //           text: 'Reset password',
                            //           style: TextStyle(
                            //             fontFamily: FontFamilyHelper.cairo,
                            //             fontSize: 16.sp,
                            //             fontWeight: FontWeightHelper.semiBold,
                            //             color: AppColors.greyBlueColor,
                            //           ),
                            //           recognizer: TapGestureRecognizer()
                            //             ..onTap = () => context.push(
                            //               ResetPasswordScreen.routePath,
                            //             ),
                            //         ),
                            //       ],
                            //     ),
                            //   ),
                            // ),
                          ],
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

  /// Validates the form and calls [AuthCubit.login].
  /// Per §VII-3: the Cubit assumes input is pre-validated before [login] is called.
  void _submitLogin(AuthCubit cubit) {
    if (cubit.loginFormKey.currentState?.validate() ?? false) {
      cubit.login();
    }
  }
}
