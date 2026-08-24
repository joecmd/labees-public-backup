import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/core/network/dio_client.dart';
import 'package:labees/features/cart/data/guest_cart_store.dart';
import 'package:labees/features/profile/domain/entities/user_entity.dart';
import 'package:labees/features/signup/data/apis/signup_api_service.dart';
import 'package:labees/features/signup/data/models/signup_request_body_model.dart';
import 'package:labees/features/signup/domain/repos/signup_repo.dart';

class SignupRepoImpl implements SignupRepo {
  final SignupApiService signupApiService;

  SignupRepoImpl(this.signupApiService);

  @override
  Future<Either<ApiErrorHandler, UserEntity>> signup(
    SignupRequestBodyModel signupRequestBody,
  ) async {
    try {
      final response = await signupApiService.signUp(signupRequestBody);
      final token = response.responseData?.token ?? '';
      final user = response.responseData?.userData;
      if (token.isEmpty || user == null) {
        throw StateError('Signup response is missing the user session');
      }
      await SharedPrefHelper.setSecuredString(SharedPrefKeys.userToken, token);
      await SharedPrefHelper.setData(
        SharedPrefKeys.userDataModel,
        json.encode(user.toJson()),
      );
      SharedPrefHelper.user = user.toUser();
      DioClient.setTokenIntoHeaderAfterLogin(token);
      await _mergeGuestCart();
      return Right(user.toUser());
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<void> _mergeGuestCart() async {
    try {
      final items = await GuestCartStore.instance.mergePayload();
      if (items.isEmpty) return;
      await DioClient.getDio().post('/cart/merge', data: {'items': items});
      await GuestCartStore.instance.clear();
    } catch (_) {
      // Account creation is complete; a cart merge can retry on next login.
    }
  }
}
