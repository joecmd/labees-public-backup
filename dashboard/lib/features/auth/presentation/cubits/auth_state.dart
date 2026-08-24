import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'auth_state.freezed.dart';

@freezed
sealed class AuthState with _$AuthState {
  const factory AuthState.initial() = _Initial;

  // --- Login states ---
  const factory AuthState.loginLoading() = AuthLoginLoading;
  const factory AuthState.loginSuccess(UserRole role) = AuthLoginSuccess;
  const factory AuthState.loginError({required String message}) =
      AuthLoginError;

  // --- Create Account states ---
  const factory AuthState.createAccountLoading() = AuthCreateAccountLoading;
  const factory AuthState.createAccountSuccess() = AuthCreateAccountSuccess;
  const factory AuthState.createAccountError({required String message}) =
      AuthCreateAccountError;

  // --- Reset Password states ---
  const factory AuthState.resetPasswordLoading() = AuthResetPasswordLoading;
  const factory AuthState.resetPasswordSuccess() = AuthResetPasswordSuccess;
  const factory AuthState.resetPasswordError({required String message}) =
      AuthResetPasswordError;

  // --- OTP Verification states ---
  const factory AuthState.otpVerificationLoading() = AuthOtpVerificationLoading;
  const factory AuthState.otpVerificationSuccess(OtpOrigin origin) =
      AuthOtpVerificationSuccess;
  const factory AuthState.otpVerificationError({required String message}) =
      AuthOtpVerificationError;

  // --- New Password states ---
  const factory AuthState.newPasswordLoading() = AuthNewPasswordLoading;
  const factory AuthState.newPasswordSuccess() = AuthNewPasswordSuccess;
  const factory AuthState.newPasswordError({required String message}) =
      AuthNewPasswordError;
  // Password visibility is NOT a Cubit state — managed via StatefulWidget/setState
  // per constitution §VII-3 (simple local UI state rule).
}
