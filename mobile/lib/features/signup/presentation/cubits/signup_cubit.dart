import 'package:flutter/material.dart';
import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/features/signup/data/models/signup_request_body_model.dart';
import 'package:labees/features/signup/domain/usecases/signup_usecase.dart';
import 'package:labees/features/signup/presentation/cubits/signup_state.dart';

class SignupCubit extends SafeCubit<SignupState> {
  final SignupUsecase _signupUsecase;

  SignupCubit(this._signupUsecase) : super(SignupState.initial());

  @override
  Future<void> close() {
    // dispose Signup
    firstNameController.dispose();
    lastNameController.dispose();
    signupEmailController.dispose();
    phoneController.dispose();
    signupPasswordController.dispose();
    confirmPasswordController.dispose();
    return super.close();
  }

  // Signup form controllers
  final GlobalKey<FormState> signupFormKey = GlobalKey<FormState>();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController signupEmailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  // Retained for the legacy standalone gender widget; verified-phone signup
  // no longer asks the shopper for this field.
  Gender signupGender = Gender.male;
  final TextEditingController signupPasswordController =
      TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Signup
  Future<void> signup({required String firebaseIdToken}) async {
    emit(SignupState.signupLoading());
    final response = await _signupUsecase.call(
      SignupRequestBodyModel(
        firstName: firstNameController.text.trim(),
        lastName: lastNameController.text.trim(),
        email: signupEmailController.text,
        phoneNumber: normalizedPhoneNumber,
        password: signupPasswordController.text,
        confirmPassword: confirmPasswordController.text,
        firebaseIdToken: firebaseIdToken,
      ),
    );
    response.fold((error) {
      emit(
        SignupState.signupError(
          message: error.apiErrorModel.errorMessage ?? 'Unknown error',
        ),
      );
    }, (data) => emit(SignupState.signupSuccess(data)));
  }

  String get normalizedPhoneNumber {
    final digits = phoneController.text.replaceAll(RegExp(r'\D'), '');
    final local = digits.startsWith('974') ? digits.substring(3) : digits;
    return '+974$local';
  }
}
