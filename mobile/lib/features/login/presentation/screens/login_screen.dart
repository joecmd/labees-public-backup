import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/helpers/app_dialogs.dart';
import 'package:labees/core/helpers/app_regex.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/screens/bottom_navigation_bar_screen.dart';
import 'package:labees/core/services/auth_intent_service.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/app_phone_number_field.dart';
import 'package:labees/core/widgets/app_text_form_field.dart';
import 'package:labees/features/forget_password/presentation/screens/forget_password_screen.dart';
import 'package:labees/features/login/presentation/cubit/login_cubit.dart';
import 'package:labees/features/login/presentation/cubit/login_state.dart';
import 'package:labees/features/signup/presentation/screens/signup_screen.dart';

/// Auth screen (Stage 2.5) — single screen with Sign Up / Sign In tabs, matching
/// the Pronto reference. Signup opens the verified-phone registration flow.
/// Sign in has Email/
/// Password/Forgot/Remember-Me. Both show an OR divider + Continue-with-Google
/// (wired in the Google-auth step).
@RoutePage()
class LoginScreen extends StatefulWidget implements AutoRouteWrapper {
  static const String path = '/login';
  const LoginScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(create: (_) => getIt<LoginCubit>(), child: this);
  }

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _signUp = false; // false = Sign In, true = Sign Up
  bool _rememberMe = false;
  bool _phoneSignIn = false;
  int _phoneStep = 0;
  bool _phoneVerificationBusy = false;
  String? _phoneVerificationId;
  String? _phoneVerificationError;
  Timer? _phoneVerificationTimer;
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _phoneOtpController = TextEditingController();

  @override
  void dispose() {
    _phoneVerificationTimer?.cancel();
    _phoneController.dispose();
    _phoneOtpController.dispose();
    super.dispose();
  }

  void _onLoginState(BuildContext context, LoginState state) {
    state.whenOrNull(
      loginLoading: () => AppDialogs.showLoadingDialog(context),
      loginSuccess: (_) async {
        Navigator.of(context).pop(); // dismiss loading
        if (context.router.canPop()) {
          await context.router.maybePop();
        } else {
          await context.router.replacePath(BottomNavigationBarScreen.path);
        }
        unawaited(AuthIntentService.instance.completeLogin());
      },
      loginError: (message) {
        Navigator.of(context).pop();
        AppDialogs.showDialogError(context, message);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: BlocListener<LoginCubit, LoginState>(
          listenWhen: (_, c) =>
              c is LoginLoading || c is LoginSuccess || c is LoginError,
          listener: _onLoginState,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 26.w),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Gap(60.h),
                  Hero(
                    tag: kLogoTag,
                    child: Image.asset(
                      AppImages.wordmarkNavy,
                      width: 160.w,
                      height: 100.h,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Gap(40.h),
                  _tabs(),
                  Gap(32.h),
                  if (_signUp)
                    _signUpForm()
                  else if (_phoneSignIn)
                    _phoneSignInForm()
                  else
                    _signInForm(),
                  Gap(24.h),
                  _orDivider(),
                  Gap(16.h),
                  _googleButton(),
                  Gap(24.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabs() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _tab(
          label: 'Sign Up',
          selected: _signUp,
          onTap: () {
            setState(() {
              _signUp = true;
              _phoneSignIn = false;
            });
          },
        ),
        Gap(16.w),
        _tab(
          label: 'Sign In',
          selected: !_signUp,
          onTap: () {
            setState(() {
              _signUp = false;
              _phoneSignIn = false;
            });
          },
        ),
      ],
    );
  }

  Widget _tab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.mainDarkBlueColor : Colors.transparent,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: AppColors.mainDarkBlueColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.mainDarkBlueColor,
          ),
        ),
      ),
    );
  }

  // ─── Sign In ───────────────────────────────────────────────────────────────
  Widget _signInForm() {
    final cubit = context.read<LoginCubit>();
    return Form(
      key: cubit.loginFormKey,
      child: Column(
        children: [
          AppTextFormField(
            controller: cubit.loginEmailController,
            hintText: 'Email',
            validator: (v) => (v == null || !AppRegex.isEmailValid(v))
                ? 'Enter a valid email'
                : null,
          ),
          Gap(16.h),
          AppTextFormField(
            controller: cubit.loginPasswordController,
            hintText: 'Password',
            isObscure: true,
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Enter your password' : null,
          ),
          Gap(8.h),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: GestureDetector(
              onTap: () => context.router.pushPath(ForgetPasswordScreen.path),
              child: Text(
                context.tr(LocaleKeys.auth_forgetPassword),
                style: TextStyles.cairo13BlackBold,
              ),
            ),
          ),
          Gap(8.h),
          Row(
            children: [
              Checkbox(
                value: _rememberMe,
                activeColor: AppColors.mainDarkBlueColor,
                onChanged: (v) => setState(() => _rememberMe = v ?? false),
              ),
              const Text('Remember Me'),
            ],
          ),
          Gap(16.h),
          SizedBox(
            width: double.infinity,
            child: AppTextButton(
              text: 'Sign In',
              backgroundColor: AppColors.mainDarkBlueColor,
              onPressed: () {
                if (cubit.loginFormKey.currentState?.validate() ?? false) {
                  cubit.login();
                }
              },
            ),
          ),
          Gap(10.h),
          TextButton(
            onPressed: () {
              setState(() {
                _phoneSignIn = true;
                _phoneStep = 0;
                _phoneVerificationError = null;
              });
            },
            child: const Text('Sign in with phone'),
          ),
        ],
      ),
    );
  }

  Widget _phoneSignInForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Sign in with phone',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
        Gap(8.h),
        Text(
          _phoneStep == 0
              ? 'We will send a verification code to your phone.'
              : context.tr(LocaleKeys.auth_weSentCodeToPhone),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14.sp, color: AppColors.greyColor),
        ),
        if (_phoneVerificationError != null) ...[
          Gap(12.h),
          Text(
            _phoneVerificationError!,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.redColor),
          ),
        ],
        Gap(20.h),
        if (_phoneStep == 0) ...[
          AppPhoneNumberField(
            hintText: context.tr(LocaleKeys.auth_phoneHint),
            controller: _phoneController,
            suffixIcon: Icons.phone_outlined,
            invalidNumberMessage: context.tr(LocaleKeys.auth_phoneErrorMessage),
          ),
          Gap(18.h),
          AppTextButton(
            onPressed: _phoneVerificationBusy ? null : _sendPhoneCode,
            text: _phoneVerificationBusy
                ? context.tr(LocaleKeys.auth_sendingCode)
                : context.tr(LocaleKeys.auth_sendVerificationCode),
          ),
        ] else ...[
          AppTextFormField(
            controller: _phoneOtpController,
            hintText: context.tr(
              LocaleKeys.auth_pleaseEnterTheVerificationCode,
            ),
            suffixIcon: Icons.sms_outlined,
            keyboardType: TextInputType.number,
            validator: (_) => null,
          ),
          Gap(18.h),
          AppTextButton(
            onPressed: _phoneVerificationBusy ? null : _verifyPhoneCode,
            text: context.tr(LocaleKeys.auth_verifyAndContinue),
          ),
          TextButton(
            onPressed: _phoneVerificationBusy ? null : _sendPhoneCode,
            child: Text(context.tr(LocaleKeys.auth_resend)),
          ),
        ],
        TextButton(
          onPressed: _phoneVerificationBusy
              ? null
              : () {
                  _phoneVerificationTimer?.cancel();
                  setState(() {
                    _phoneSignIn = false;
                    _phoneStep = 0;
                    _phoneVerificationError = null;
                  });
                },
          child: const Text('Use email and password instead'),
        ),
      ],
    );
  }

  String? _normalizedPhone() {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    final local = digits.startsWith('974') ? digits.substring(3) : digits;
    if (local.length != 8) return null;
    return '+974$local';
  }

  Future<void> _sendPhoneCode() async {
    final phoneNumber = _normalizedPhone();
    if (phoneNumber == null) {
      setState(() {
        _phoneVerificationError = context.tr(LocaleKeys.auth_phoneErrorMessage);
      });
      return;
    }

    setState(() {
      _phoneVerificationBusy = true;
      _phoneVerificationError = null;
    });
    _phoneVerificationTimer?.cancel();
    _phoneVerificationTimer = Timer(const Duration(seconds: 45), () {
      if (!mounted || !_phoneVerificationBusy) return;
      setState(() {
        _phoneVerificationBusy = false;
        _phoneVerificationError = context.tr(
          LocaleKeys.auth_phoneVerificationTimedOut,
        );
      });
    });

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 45),
        verificationCompleted: _completePhoneVerification,
        verificationFailed: (error) {
          _phoneVerificationTimer?.cancel();
          if (!mounted) return;
          setState(() {
            _phoneVerificationBusy = false;
            _phoneVerificationError = _phoneAuthErrorMessage(error);
          });
        },
        codeSent: (verificationId, _) {
          _phoneVerificationTimer?.cancel();
          if (!mounted) return;
          setState(() {
            _phoneVerificationId = verificationId;
            _phoneVerificationBusy = false;
            _phoneVerificationError = null;
            _phoneStep = 1;
          });
        },
        codeAutoRetrievalTimeout: (verificationId) {
          _phoneVerificationId = verificationId;
          _phoneVerificationTimer?.cancel();
          if (mounted && _phoneVerificationBusy) {
            setState(() {
              _phoneVerificationBusy = false;
              _phoneVerificationError = context.tr(
                LocaleKeys.auth_phoneVerificationTimedOut,
              );
            });
          }
        },
      );
    } on FirebaseAuthException catch (error) {
      _phoneVerificationTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _phoneVerificationBusy = false;
        _phoneVerificationError = _phoneAuthErrorMessage(error);
      });
    } catch (_) {
      _phoneVerificationTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _phoneVerificationBusy = false;
        _phoneVerificationError = context.tr(
          LocaleKeys.auth_phoneVerificationFailed,
        );
      });
    }
  }

  String _phoneAuthErrorMessage(FirebaseAuthException error) {
    if (error.code == 'too-many-requests') {
      return 'Firebase temporarily blocked SMS requests from this device because of unusual activity. Please wait and try again later; repeated retries extend the block.';
    }
    return error.message ?? context.tr(LocaleKeys.auth_phoneVerificationFailed);
  }

  Future<void> _verifyPhoneCode() async {
    final verificationId = _phoneVerificationId;
    if (verificationId == null || _phoneOtpController.text.trim().length != 6) {
      setState(() {
        _phoneVerificationError = context.tr(
          LocaleKeys.auth_pleaseEnterTheVerificationCode,
        );
      });
      return;
    }

    setState(() {
      _phoneVerificationBusy = true;
      _phoneVerificationError = null;
    });
    try {
      await _completePhoneVerification(
        PhoneAuthProvider.credential(
          verificationId: verificationId,
          smsCode: _phoneOtpController.text.trim(),
        ),
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _phoneVerificationBusy = false;
        _phoneVerificationError = error.code == 'too-many-requests'
            ? _phoneAuthErrorMessage(error)
            : (error.message ?? context.tr(LocaleKeys.auth_notRightCode));
      });
    }
  }

  Future<void> _completePhoneVerification(
    PhoneAuthCredential credential,
  ) async {
    _phoneVerificationTimer?.cancel();
    try {
      final result = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      final token = await result.user?.getIdToken(true);
      final phoneNumber = _normalizedPhone();
      if (token == null || phoneNumber == null) {
        throw StateError('Phone sign-in verification is missing');
      }
      if (!mounted) return;
      setState(() {
        _phoneVerificationBusy = false;
        _phoneVerificationError = null;
      });
      unawaited(FirebaseAuth.instance.signOut());
      context.read<LoginCubit>().loginWithPhone(
        phoneNumber: phoneNumber,
        firebaseIdToken: token,
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _phoneVerificationBusy = false;
        _phoneVerificationError =
            error.message ??
            context.tr(LocaleKeys.auth_phoneVerificationFailed);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _phoneVerificationBusy = false;
        _phoneVerificationError = context.tr(
          LocaleKeys.auth_phoneVerificationFailed,
        );
      });
    }
  }

  // ─── Sign Up ─────────────────────────────────────────────────────────────
  Widget _signUpForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          Icons.verified_user_outlined,
          size: 58.sp,
          color: AppColors.mainDarkBlueColor,
        ),
        Gap(16.h),
        Text(
          context.tr(LocaleKeys.auth_signupPhoneIntro),
          textAlign: TextAlign.center,
        ),
        Gap(20.h),
        AppTextButton(
          text: context.tr(LocaleKeys.auth_continueWithPhone),
          backgroundColor: AppColors.mainDarkBlueColor,
          onPressed: () => context.router.pushPath(SignupScreen.path),
        ),
      ],
    );
  }

  Widget _orDivider() {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Text('OR', style: TextStyle(color: AppColors.greyColor)),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }

  Widget _googleButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => context.read<LoginCubit>().googleSignIn(),
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          side: BorderSide(color: AppColors.heavyOffWhiteColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        icon: Text(
          'G',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
        label: Text(
          'Continue with Google',
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
      ),
    );
  }
}
