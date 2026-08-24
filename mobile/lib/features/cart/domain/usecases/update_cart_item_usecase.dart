import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/cart/data/models/update_cart_item_request_model.dart';
import 'package:labees/features/cart/data/models/update_cart_item_response_model.dart';
import 'package:labees/features/cart/domain/repos/cart_repo.dart';

class UpdateCartItemUsecase {
  final CartRepo cartRepo;

  UpdateCartItemUsecase(this.cartRepo);

  Future<Either<ApiErrorHandler, UpdateCartItemResponseModel>> call(
    String itemId,
    UpdateCartItemRequestModel request,
  ) {
    return cartRepo.updateCartItem(itemId, request);
  }
}
