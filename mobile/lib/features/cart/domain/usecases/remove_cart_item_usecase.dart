import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/cart/data/models/remove_cart_item_response_model.dart';
import 'package:labees/features/cart/domain/repos/cart_repo.dart';

class RemoveCartItemUsecase {
  final CartRepo cartRepo;

  RemoveCartItemUsecase(this.cartRepo);

  Future<Either<ApiErrorHandler, RemoveCartItemResponseModel>> call(
    String itemId,
  ) {
    return cartRepo.removeCartItem(itemId);
  }
}
