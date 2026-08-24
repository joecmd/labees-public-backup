import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/models/user_model.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/core/network/dio_client.dart';
import 'package:labees/features/cart/data/guest_cart_store.dart';
import 'package:labees/features/login/data/apis/login_api_service.dart';
import 'package:labees/features/login/data/models/login_request_body_model.dart';
import 'package:labees/features/profile/domain/entities/user_entity.dart';
import 'package:labees/features/login/domain/repos/login_repo.dart';

class LoginRepoImpl implements LoginRepo {
  final LoginApiService loginApiService;

  LoginRepoImpl(this.loginApiService);

  @override
  Future<Either<ApiErrorHandler, UserEntity>> login(
    LoginRequestBodyModel loginRequestBody,
  ) async {
    try {
      final response = await loginApiService.login(loginRequestBody);
      await saveUserAndToken(
        response.responseData?.token ?? '',
        response.responseData?.userData ?? UserModel(),
      );
      return Right(
        response.responseData?.userData?.toUser() ?? UserModel().toUser(),
      );
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<ApiErrorHandler, UserEntity>> loginWithPhone({
    required String phoneNumber,
    required String firebaseIdToken,
  }) async {
    try {
      final response = await loginApiService.phoneLogin({
        'phoneNumber': phoneNumber,
        'firebaseIdToken': firebaseIdToken,
      });
      await saveUserAndToken(
        response.responseData?.token ?? '',
        response.responseData?.userData ?? UserModel(),
      );
      return Right(
        response.responseData?.userData?.toUser() ?? UserModel().toUser(),
      );
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<ApiErrorHandler, UserEntity>> loginWithGoogle(
    String idToken,
  ) async {
    try {
      final response = await loginApiService.googleLogin({'idToken': idToken});
      await saveUserAndToken(
        response.responseData?.token ?? '',
        response.responseData?.userData ?? UserModel(),
      );
      return Right(
        response.responseData?.userData?.toUser() ?? UserModel().toUser(),
      );
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<void> saveUserAndToken(String token, UserModel user) async {
    await SharedPrefHelper.setSecuredString(SharedPrefKeys.userToken, token);
    await SharedPrefHelper.setData(
      SharedPrefKeys.userDataModel,
      json.encode(user.toJson()),
    );
    SharedPrefHelper.user = user.toUser();
    DioClient.setTokenIntoHeaderAfterLogin(token);
    // Guest-first (Stage 2.5): fold any local guest cart into the account cart.
    await _mergeGuestCart();
  }

  /// POST the local guest cart to /cart/merge (now that we're authenticated),
  /// then clear it. Best-effort — a merge failure must not block login.
  Future<void> _mergeGuestCart() async {
    try {
      final items = await GuestCartStore.instance.mergePayload();
      if (items.isEmpty) return;
      await DioClient.getDio().post('/cart/merge', data: {'items': items});
      await GuestCartStore.instance.clear();
    } catch (_) {
      // ignore — items remain locally and can be retried next login
    }
  }
}
