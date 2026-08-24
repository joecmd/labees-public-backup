import 'package:flutter/material.dart';
import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:labees/features/forget_password/domain/repos/forget_password_repo.dart';
import 'package:labees/features/forget_password/presentation/cubits/forget_password_state.dart';

class ForgetPasswordCubit extends SafeCubit<ForgetPasswordState> {
  ForgetPasswordCubit(this._repo) : super(const ForgetPasswordState.initial());

  final ForgetPasswordRepo _repo;
  final GlobalKey<FormState> forgetPasswordCodeFormKey = GlobalKey<FormState>();
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController forgetPasswordCodeController =
      TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  String? resetToken;

  static String qatarPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final local = digits.length > 8
        ? digits.substring(digits.length - 8)
        : digits;
    return '+974$local';
  }

  Future<void> submitPhoneNumber() async {
    emit(const ForgetPasswordState.submitNumberLoading());
    final result = await _repo.submitPhoneNumber(
      qatarPhone(phoneNumberController.text),
    );
    result.fold(
      (error) => emit(
        ForgetPasswordState.submitNumberError(
          error.apiErrorModel.errorMessage ??
              'Could not send verification code',
        ),
      ),
      (_) => emit(
        const ForgetPasswordState.submitNumberSuccess(
          'If the number exists, a verification code was sent.',
        ),
      ),
    );
  }

  Future<void> submitCode(String phoneNumber) async {
    emit(const ForgetPasswordState.codeLoading());
    final result = await _repo.submitCode(
      phoneNumber,
      forgetPasswordCodeController.text.trim(),
    );
    result.fold(
      (error) => emit(
        ForgetPasswordState.codeError(
          error.apiErrorModel.errorMessage ?? 'Invalid verification code',
        ),
      ),
      (token) {
        resetToken = token;
        emit(const ForgetPasswordState.submitCodeSuccess('Code verified'));
      },
    );
  }

  Future<void> resendCode(String phoneNumber) async {
    emit(const ForgetPasswordState.codeLoading());
    final result = await _repo.resendCode(phoneNumber);
    result.fold(
      (error) => emit(
        ForgetPasswordState.codeError(
          error.apiErrorModel.errorMessage ?? 'Could not resend code',
        ),
      ),
      (_) => emit(const ForgetPasswordState.resendCodeSuccess('Code resent')),
    );
  }

  Future<void> resetPassword() async {
    final token = resetToken;
    if (token == null) return;
    emit(const ForgetPasswordState.codeLoading());
    final result = await _repo.resetPassword(token, newPasswordController.text);
    result.fold(
      (error) => emit(
        ForgetPasswordState.codeError(
          error.apiErrorModel.errorMessage ?? 'Could not reset password',
        ),
      ),
      (_) => emit(
        const ForgetPasswordState.resetSuccess(
          'Password reset successfully. You can now sign in.',
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    phoneNumberController.dispose();
    forgetPasswordCodeController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    return super.close();
  }
}
