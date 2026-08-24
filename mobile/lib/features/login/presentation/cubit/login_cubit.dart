import 'package:flutter/material.dart';
import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:labees/features/login/data/models/login_request_body_model.dart';
import 'package:labees/features/login/domain/usecases/login_usecase.dart';
import 'package:labees/features/login/presentation/cubit/login_state.dart';

class LoginCubit extends SafeCubit<LoginState> {
  final LoginUsecase _loginUsecase;

  LoginCubit(this._loginUsecase) : super(LoginState.initial());

  @override
  Future<void> close() {
    // dispose Login
    loginEmailController.dispose();
    loginPasswordController.dispose();
    return super.close();
  }

  // Login form controllers
  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  final TextEditingController loginEmailController = TextEditingController();
  final TextEditingController loginPasswordController = TextEditingController();

  // Login
  Future<void> login() async {
    emit(LoginState.loginLoading());
    final result = await _loginUsecase.call(
      LoginRequestBodyModel(
        email: loginEmailController.text,
        password: loginPasswordController.text,
      ),
    );
    result.fold(
      (error) => emit(
        LoginState.loginError(
          message: error.apiErrorModel.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) => emit(LoginState.loginSuccess(data)),
    );
  }

  Future<void> loginWithPhone({
    required String phoneNumber,
    required String firebaseIdToken,
  }) async {
    emit(LoginState.loginLoading());
    final result = await _loginUsecase.phone(
      phoneNumber: phoneNumber,
      firebaseIdToken: firebaseIdToken,
    );
    result.fold(
      (error) => emit(
        LoginState.loginError(
          message: error.apiErrorModel.errorMessage ?? 'Phone sign-in failed',
        ),
      ),
      (data) => emit(LoginState.loginSuccess(data)),
    );
  }

  /// Google sign-in (Stage 2.5): run the Google SDK, get the ID token, and send
  /// it to the backend (/auth/google) which issues our JWT. Reuses the same
  /// login states so the screen's existing listener handles it. `serverClientId`
  /// is the Firebase Web client ID so the backend can verify the token.
  Future<void> googleSignIn() async {
    final googleSignIn = GoogleSignIn(
      serverClientId:
          '122730624227-7nt6vu6pnqomuehr52fa55p209i4jioc.apps.googleusercontent.com',
    );
    try {
      // Clear any cached Google session first so the account picker ALWAYS
      // shows — otherwise it silently reuses the previously-signed-in account
      // and the user can't switch to a different one.
      try {
        await googleSignIn.signOut();
      } catch (_) {
        // A stale/missing native Google session must not prevent a fresh login.
      }
      final account = await googleSignIn.signIn();
      if (account == null) return; // user cancelled — no state change
      emit(LoginState.loginLoading());
      final auth = await account.authentication;
      final idToken = auth.idToken;
      if (idToken == null || idToken.isEmpty) {
        emit(
          const LoginState.loginError(
            message: 'Google sign-in failed — no token',
          ),
        );
        return;
      }
      // Exchange the Google credential for a Firebase ID token tied to this
      // exact Labees Firebase project. The backend can then verify the same
      // project token used by phone signup instead of relying on an OAuth
      // audience that can differ between Android builds.
      final firebaseCredential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: auth.accessToken,
      );
      final firebaseResult = await FirebaseAuth.instance.signInWithCredential(
        firebaseCredential,
      );
      final firebaseIdToken = await firebaseResult.user?.getIdToken(true);
      if (firebaseIdToken == null || firebaseIdToken.isEmpty) {
        emit(
          const LoginState.loginError(
            message: 'Google sign-in failed — no Firebase token',
          ),
        );
        return;
      }
      final result = await _loginUsecase.google(firebaseIdToken);
      result.fold(
        (error) => emit(
          LoginState.loginError(
            message:
                error.apiErrorModel.errorMessage ?? 'Google sign-in failed',
          ),
        ),
        (data) => emit(LoginState.loginSuccess(data)),
      );
    } catch (e) {
      emit(LoginState.loginError(message: 'Google sign-in failed: $e'));
    }
  }
}
