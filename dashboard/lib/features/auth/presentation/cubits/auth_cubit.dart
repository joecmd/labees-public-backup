import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/helpers/shared_pref_helper.dart';
import 'package:labees_dashboard/features/auth/data/repos/auth_repo_impl.dart';
import 'package:labees_dashboard/features/auth/presentation/cubits/auth_state.dart';
import 'package:labees_dashboard/features/vendor/data/services/brand_service.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class AuthCubit extends Cubit<AuthState> {
  final AuthRepoImpl _authRepo;
  final BrandService _brandService;

  AuthCubit(this._authRepo, this._brandService)
    : super(const AuthState.initial());

  bool brandSetupRequired = false;

  // ---------------------------------------------------------------------------
  // Text controllers
  // ---------------------------------------------------------------------------

  // Login
  final TextEditingController emailController = TextEditingController();
  final TextEditingController loginPasswordController = TextEditingController();

  // Create Account
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController createEmailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController licenseNumberController = TextEditingController();
  final TextEditingController createPasswordController =
      TextEditingController();
  final TextEditingController createConfirmPasswordController =
      TextEditingController();

  // Reset Password
  final TextEditingController resetEmailController = TextEditingController();

  // OTP
  final TextEditingController otpController = TextEditingController();

  // New Password
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController newConfirmPasswordController =
      TextEditingController();

  String? _passwordResetPhone;
  String? _passwordResetToken;

  static String _qatarPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final local = digits.length > 8
        ? digits.substring(digits.length - 8)
        : digits;
    return '+974$local';
  }

  // ---------------------------------------------------------------------------
  // Form keys
  // ---------------------------------------------------------------------------

  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> createAccountFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> resetPasswordFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> newPasswordFormKey = GlobalKey<FormState>();

  // Password visibility is NOT managed here.
  // Each screen manages its own _obscureXxx bool via StatefulWidget/setState
  // per constitution §VII-3 (simple local UI state — must not cross widget
  // boundaries and has no effect on business logic or other screens).

  // ---------------------------------------------------------------------------
  // Login flow
  // ---------------------------------------------------------------------------

  Future<void> login() async {
    emit(const AuthState.loginLoading());

    final result = await _authRepo.login(
      email: emailController.text.trim(),
      password: loginPasswordController.text,
    );

    result.fold(
      (error) => emit(
        AuthState.loginError(
          message:
              error.apiErrorModel.errorMessage ?? 'Invalid email or password.',
        ),
      ),
      (data) async {
        brandSetupRequired = data.brandSetupRequired;
        await SharedPrefHelper.setSecuredString(
          SharedPrefKeys.userToken,
          data.token,
        );
        final role = data.user.role;
        if (role == UserRole.admin || role == UserRole.superAdmin) {
          emit(const AuthState.loginSuccess(UserRole.admin));
        } else if (role == UserRole.brandOwner) {
          // Prime the brand cache from /brands/me now — the login payload has
          // no brand (not even the logo), so this makes the full brand available
          // app-wide the moment the vendor lands on the dashboard. Failure is
          // non-fatal: the Store screen's own load will retry later.
          // Authentication has already succeeded. Never hold the login spinner
          // on a secondary brand fetch; the vendor dashboard performs its own
          // visible, retryable initialization.
          unawaited(_brandService.refresh());
          emit(const AuthState.loginSuccess(UserRole.brandOwner));
        } else {
          emit(
            const AuthState.loginError(message: 'Invalid email or password.'),
          );
        }
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Create Account flow
  // ---------------------------------------------------------------------------

  Future<void> createAccountSubmit() async {
    emit(const AuthState.createAccountLoading());
    // TODO(#issue): Stub — awaits real API integration.
    await Future.delayed(const Duration(milliseconds: 300));
    emit(const AuthState.createAccountSuccess());
  }

  // ---------------------------------------------------------------------------
  // Reset Password flow
  // ---------------------------------------------------------------------------

  Future<void> resetPasswordSubmit() async {
    emit(const AuthState.resetPasswordLoading());
    final phone = _qatarPhone(resetEmailController.text);
    final result = await _authRepo.requestPasswordReset(phone);
    result.fold(
      (error) => emit(
        AuthState.resetPasswordError(
          message:
              error.apiErrorModel.errorMessage ??
              'Could not send a verification code.',
        ),
      ),
      (_) {
        _passwordResetPhone = phone;
        emit(const AuthState.resetPasswordSuccess());
      },
    );
  }

  // ---------------------------------------------------------------------------
  // OTP Verification flow
  // ---------------------------------------------------------------------------

  Future<void> verifyOtp(OtpOrigin origin) async {
    emit(const AuthState.otpVerificationLoading());
    if (origin == OtpOrigin.createAccount) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      emit(AuthState.otpVerificationSuccess(origin));
      return;
    }
    if (_passwordResetPhone == null) {
      emit(
        const AuthState.otpVerificationError(
          message: 'Your reset session expired. Please start again.',
        ),
      );
      return;
    }
    final result = await _authRepo.verifyPasswordResetCode(
      phoneNumber: _passwordResetPhone!,
      code: otpController.text.trim(),
    );
    result.fold(
      (error) => emit(
        AuthState.otpVerificationError(
          message:
              error.apiErrorModel.errorMessage ??
              'Invalid or expired verification code.',
        ),
      ),
      (token) {
        _passwordResetToken = token;
        emit(AuthState.otpVerificationSuccess(origin));
      },
    );
  }

  Future<void> resendPasswordResetCode() async {
    final phone = _passwordResetPhone;
    if (phone == null) return;
    emit(const AuthState.otpVerificationLoading());
    final result = await _authRepo.requestPasswordReset(phone);
    result.fold(
      (error) => emit(
        AuthState.otpVerificationError(
          message: error.apiErrorModel.errorMessage ?? 'Could not resend code.',
        ),
      ),
      (_) => emit(const AuthState.initial()),
    );
  }

  // ---------------------------------------------------------------------------
  // New Password flow
  // ---------------------------------------------------------------------------

  Future<void> newPasswordSubmit() async {
    emit(const AuthState.newPasswordLoading());
    final token = _passwordResetToken;
    if (token == null) {
      emit(
        const AuthState.newPasswordError(
          message: 'Your reset session expired. Please start again.',
        ),
      );
      return;
    }
    final result = await _authRepo.resetPassword(
      resetToken: token,
      newPassword: newPasswordController.text,
    );
    result.fold(
      (error) => emit(
        AuthState.newPasswordError(
          message:
              error.apiErrorModel.errorMessage ?? 'Could not reset password.',
        ),
      ),
      (_) {
        _passwordResetToken = null;
        _passwordResetPhone = null;
        emit(const AuthState.newPasswordSuccess());
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Dispose
  // ---------------------------------------------------------------------------

  @override
  Future<void> close() {
    emailController.dispose();
    loginPasswordController.dispose();
    fullNameController.dispose();
    createEmailController.dispose();
    phoneController.dispose();
    licenseNumberController.dispose();
    createPasswordController.dispose();
    createConfirmPasswordController.dispose();
    resetEmailController.dispose();
    otpController.dispose();
    newPasswordController.dispose();
    newConfirmPasswordController.dispose();
    return super.close();
  }
}
