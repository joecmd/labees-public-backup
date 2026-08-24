import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/cart/data/apis/cart_api_service.dart';
import 'package:labees/features/cart/data/models/add_to_cart_request_model.dart';
import 'package:labees/features/cart/data/models/add_to_cart_response_model.dart';
import 'package:labees/features/cart/data/models/get_cart_response_model.dart';
import 'package:labees/features/cart/data/models/remove_cart_item_response_model.dart';
import 'package:labees/features/cart/data/models/update_cart_item_request_model.dart';
import 'package:labees/features/cart/data/models/update_cart_item_response_model.dart';
import 'package:labees/features/cart/domain/repos/cart_repo.dart';

class CartRepoImpl implements CartRepo {
  final CartApiService cartApiService;

  CartRepoImpl(this.cartApiService);

  @override
  Future<Either<ApiErrorHandler, GetCartResponseModel>> getCart() async {
    try {
      final response = await cartApiService.getCart();
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<Either<ApiErrorHandler, AddToCartResponseModel>> addToCart(
    AddToCartRequestModel request,
  ) async {
    try {
      final response = await cartApiService.addToCart(request);
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<Either<ApiErrorHandler, UpdateCartItemResponseModel>> updateCartItem(
    String itemId,
    UpdateCartItemRequestModel request,
  ) async {
    try {
      final response = await cartApiService.updateCartItem(itemId, request);
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<Either<ApiErrorHandler, RemoveCartItemResponseModel>> removeCartItem(
    String itemId,
  ) async {
    try {
      final response = await cartApiService.removeCartItem(itemId);
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
