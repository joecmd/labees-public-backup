import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/cart/data/models/add_to_cart_request_model.dart';
import 'package:labees/features/cart/data/models/add_to_cart_response_model.dart';
import 'package:labees/features/cart/domain/repos/cart_repo.dart';

class AddToCartUsecase {
  final CartRepo cartRepo;

  AddToCartUsecase(this.cartRepo);

  Future<Either<ApiErrorHandler, AddToCartResponseModel>> call(
    AddToCartRequestModel request,
  ) {
    return cartRepo.addToCart(request);
  }
}
