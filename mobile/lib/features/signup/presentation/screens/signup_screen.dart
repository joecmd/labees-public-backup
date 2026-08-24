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
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/widgets/app_phone_number_field.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/app_text_form_field.dart';
import 'package:labees/features/signup/presentation/cubits/signup_cubit.dart';
import 'package:labees/features/signup/presentation/cubits/signup_state.dart';
import 'package:labees/features/signup/presentation/widgets/accept_terms_and_privacy.dart';
import 'package:labees/features/signup/presentation/widgets/already_have_account.dart';
import 'package:labees/features/signup/presentation/widgets/signup_form.dart';

@RoutePage()
class SignupScreen extends StatefulWidget implements AutoRouteWrapper {
  const SignupScreen({super.key});
  static const String path = '/signup';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(create: (_) => getIt<SignupCubit>(), child: this);
  }

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _otpController = TextEditingController();
  String? _verificationId;
  String? _firebaseIdToken;
  String? _verificationError;
  bool _verificationBusy = false;
  Timer? _verificationTimer;
  int _step = 0;

  Future<void> _safeFirebaseSignOut() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      // Signup already succeeded on our backend. A missing/stale native
      // Firebase session must not surface a Pigeon error or block navigation.
    }
  }

  @override
  void dispose() {
    _verificationTimer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final cubit = context.read<SignupCubit>();
    final localDigits = cubit.phoneController.text.replaceAll(
      RegExp(r'\D'),
      '',
    );
    final local = localDigits.startsWith('974')
        ? localDigits.substring(3)
        : localDigits;
    if (local.length != 8) {
      setState(() {
        _verificationError = context.tr(LocaleKeys.auth_phoneErrorMessage);
      });
      return;
    }

    setState(() {
      _verificationBusy = true;
      _verificationError = null;
    });
    _verificationTimer?.cancel();
    _verificationTimer = Timer(const Duration(seconds: 45), () {
      if (!mounted || !_verificationBusy) return;
      setState(() {
        _verificationBusy = false;
        _verificationError = context.tr(
          LocaleKeys.auth_phoneVerificationTimedOut,
        );
      });
    });
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+974$local',
        timeout: const Duration(seconds: 45),
        verificationCompleted: _completePhoneVerification,
        verificationFailed: (error) {
          _verificationTimer?.cancel();
          if (!mounted) return;
          setState(() {
            _verificationBusy = false;
            _verificationError = _phoneAuthErrorMessage(error);
          });
        },
        codeSent: (verificationId, _) {
          _verificationTimer?.cancel();
          if (!mounted) return;
          setState(() {
            _verificationId = verificationId;
            _verificationBusy = false;
            _step = 1;
          });
        },
        codeAutoRetrievalTimeout: (verificationId) {
          _verificationId = verificationId;
          _verificationTimer?.cancel();
          if (mounted && _verificationBusy) {
            setState(() {
              _verificationBusy = false;
              _verificationError = context.tr(
                LocaleKeys.auth_phoneVerificationTimedOut,
              );
            });
          }
        },
      );
    } on FirebaseAuthException catch (error) {
      _verificationTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _verificationBusy = false;
        _verificationError = _phoneAuthErrorMessage(error);
      });
    } catch (_) {
      _verificationTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _verificationBusy = false;
        _verificationError = context.tr(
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

  Future<void> _verifyCode() async {
    final verificationId = _verificationId;
    if (verificationId == null || _otpController.text.trim().length != 6) {
      setState(() {
        _verificationError = context.tr(
          LocaleKeys.auth_pleaseEnterTheVerificationCode,
        );
      });
      return;
    }
    setState(() {
      _verificationBusy = true;
      _verificationError = null;
    });
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: _otpController.text.trim(),
      );
      await _completePhoneVerification(credential);
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _verificationBusy = false;
        _verificationError =
            error.message ?? context.tr(LocaleKeys.auth_notRightCode);
      });
    }
  }

  Future<void> _completePhoneVerification(
    PhoneAuthCredential credential,
  ) async {
    _verificationTimer?.cancel();
    try {
      final result = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      final token = await result.user?.getIdToken(true);
      if (token == null) {
        throw StateError('Phone verification token is missing');
      }
      if (!mounted) return;
      setState(() {
        _firebaseIdToken = token;
        _verificationBusy = false;
        _verificationError = null;
        _step = 2;
      });
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _verificationBusy = false;
        _verificationError =
            error.message ??
            context.tr(LocaleKeys.auth_phoneVerificationFailed);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<SignupCubit, SignupState>(
        listenWhen: (_, current) =>
            current is SignupError ||
            current is SignupSuccess ||
            current is SignupLoading,
        listener: (context, state) {
          state.whenOrNull(
            signupLoading: () => AppDialogs.showLoadingDialog(context),
            signupSuccess: (_) {
              unawaited(_safeFirebaseSignOut());
              Navigator.of(context).pop(); // dismiss loading dialog
              context.router.replaceAll([const BottomNavigationBarRoute()]);
            },
            signupError: (message) {
              context.pop();
              AppDialogs.showDialogError(context, message);
            },
          );
        },
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 26.w),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Gap(55.h),
                  Hero(
                    tag: kLogoTag,
                    child: Image.asset(
                      AppImages.wordmarkNavy,
                      width: 126.w,
                      height: 85.h,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Gap(32.h),
                  _stepHeader(),
                  Gap(24.h),
                  if (_verificationError != null) ...[
                    Text(
                      _verificationError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.redColor),
                    ),
                    Gap(14.h),
                  ],
                  _stepBody(),
                  Gap(26.h),
                  AlreadyHaveAccount(),
                  Gap(30.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepHeader() => Column(
    children: [
      Text(
        _step == 0
            ? context.tr(LocaleKeys.auth_verifyYourPhone)
            : _step == 1
            ? context.tr(LocaleKeys.auth_weSentCodeToPhone)
            : context.tr(LocaleKeys.auth_completeYourAccount),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 22.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
      Gap(8.h),
      Text(
        context.tr(
          LocaleKeys.auth_signupStep,
          namedArgs: {'step': '${_step + 1}'},
        ),
      ),
    ],
  );

  Widget _stepBody() {
    final cubit = context.read<SignupCubit>();
    if (_step == 0) {
      return Column(
        children: [
          AppPhoneNumberField(
            hintText: context.tr(LocaleKeys.auth_phoneHint),
            controller: cubit.phoneController,
            suffixIcon: Icons.phone_outlined,
            invalidNumberMessage: context.tr(LocaleKeys.auth_phoneErrorMessage),
          ),
          Gap(18.h),
          AppTextButton(
            onPressed: _verificationBusy ? null : _sendCode,
            text: _verificationBusy
                ? context.tr(LocaleKeys.auth_sendingCode)
                : context.tr(LocaleKeys.auth_sendVerificationCode),
          ),
        ],
      );
    }
    if (_step == 1) {
      return Column(
        children: [
          AppTextFormField(
            controller: _otpController,
            hintText: context.tr(
              LocaleKeys.auth_pleaseEnterTheVerificationCode,
            ),
            suffixIcon: Icons.sms_outlined,
            keyboardType: TextInputType.number,
            validator: (_) => null,
          ),
          Gap(18.h),
          AppTextButton(
            onPressed: _verificationBusy ? null : _verifyCode,
            text: context.tr(LocaleKeys.auth_verifyAndContinue),
          ),
          TextButton(
            onPressed: _verificationBusy ? null : _sendCode,
            child: Text(context.tr(LocaleKeys.auth_resend)),
          ),
        ],
      );
    }
    return Form(
      key: cubit.signupFormKey,
      child: Column(
        children: [
          const SignupForm(),
          Gap(18.h),
          AppTextButton(
            onPressed: () {
              if (cubit.signupFormKey.currentState?.validate() ?? false) {
                cubit.signup(firebaseIdToken: _firebaseIdToken!);
              }
            },
            text: context.tr(LocaleKeys.auth_createAccount),
          ),
          Gap(35.h),
          AcceptTermsAndPrivacy(),
        ],
      ),
    );
  }
}
