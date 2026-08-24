import 'package:dartz/dartz.dart';

import '../../../../core/network/api_error_handler.dart';
import '../../data/models/get_order_details_response_model.dart';
import '../../data/models/list_orders_response_model.dart';

abstract class OrdersRepo {
  Future<Either<ApiErrorHandler, ListOrdersResponseModel>> getUserOrders();

  Future<Either<ApiErrorHandler, GetOrderDetailsResponseModel>> getOrderDetails(
    String orderId,
  );
}
