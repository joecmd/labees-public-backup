import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/cart/data/models/get_cart_response_model.dart';
import 'package:labees/features/cart/domain/repos/cart_repo.dart';

class GetCartUsecase {
  final CartRepo cartRepo;

  GetCartUsecase(this.cartRepo);

  Future<Either<ApiErrorHandler, GetCartResponseModel>> call() {
    return cartRepo.getCart();
  }
}
