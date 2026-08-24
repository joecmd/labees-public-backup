import 'package:freezed_annotation/freezed_annotation.dart';

part 'forget_password_state.freezed.dart';

@freezed
class ForgetPasswordState with _$ForgetPasswordState {
  const factory ForgetPasswordState.initial() = _Initial;

  // Submit Phone Number
  const factory ForgetPasswordState.submitNumberLoading() = SubmitNumberLoading;
  const factory ForgetPasswordState.submitNumberSuccess(String message) =
      SubmitNumberSuccess;
  const factory ForgetPasswordState.submitNumberError(String error) =
      SubmitNumberError;

  // Code Screen
  const factory ForgetPasswordState.codeLoading() = CodeLoading;
  const factory ForgetPasswordState.codeError(String error) = CodeError;
  // Submit Code
  const factory ForgetPasswordState.submitCodeSuccess(String message) =
      SubmitCodeSuccess;

  const factory ForgetPasswordState.resetSuccess(String message) = ResetSuccess;

  // Resend Code
  const factory ForgetPasswordState.resendCodeSuccess(String message) =
      ResendCodeSuccess;
}
