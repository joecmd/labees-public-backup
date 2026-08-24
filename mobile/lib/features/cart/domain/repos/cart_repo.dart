import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/cart/data/models/add_to_cart_request_model.dart';
import 'package:labees/features/cart/data/models/add_to_cart_response_model.dart';
import 'package:labees/features/cart/data/models/get_cart_response_model.dart';
import 'package:labees/features/cart/data/models/remove_cart_item_response_model.dart';
import 'package:labees/features/cart/data/models/update_cart_item_request_model.dart';
import 'package:labees/features/cart/data/models/update_cart_item_response_model.dart';

abstract class CartRepo {
  Future<Either<ApiErrorHandler, GetCartResponseModel>> getCart();

  Future<Either<ApiErrorHandler, AddToCartResponseModel>> addToCart(
    AddToCartRequestModel request,
  );

  Future<Either<ApiErrorHandler, UpdateCartItemResponseModel>> updateCartItem(
    String itemId,
    UpdateCartItemRequestModel request,
  );

  Future<Either<ApiErrorHandler, RemoveCartItemResponseModel>> removeCartItem(
    String itemId,
  );
}
