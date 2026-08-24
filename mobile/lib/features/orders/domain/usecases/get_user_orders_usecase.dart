import 'package:dartz/dartz.dart';

import '../../../../core/network/api_error_handler.dart';
import '../../data/models/list_orders_response_model.dart';
import '../repos/orders_repo.dart';

class GetUserOrdersUsecase {
  final OrdersRepo _ordersRepo;

  GetUserOrdersUsecase(this._ordersRepo);

  Future<Either<ApiErrorHandler, ListOrdersResponseModel>> call() async {
    return await _ordersRepo.getUserOrders();
  }
}
