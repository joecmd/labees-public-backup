import 'package:dartz/dartz.dart';

import '../../../../core/network/api_error_handler.dart';
import '../../data/models/get_order_details_response_model.dart';
import '../repos/orders_repo.dart';

class GetOrderDetailsUsecase {
  final OrdersRepo _ordersRepo;

  GetOrderDetailsUsecase(this._ordersRepo);

  Future<Either<ApiErrorHandler, GetOrderDetailsResponseModel>> call(
    String orderId,
  ) async {
    return await _ordersRepo.getOrderDetails(orderId);
  }
}
