import 'package:dartz/dartz.dart';

import '../../../../core/network/api_error_handler.dart';
import '../../domain/repos/orders_repo.dart';
import '../apis/orders_api_service.dart';
import '../models/get_order_details_response_model.dart';
import '../models/list_orders_response_model.dart';

class OrdersRepoImpl implements OrdersRepo {
  final OrdersApiService _ordersApiService;

  OrdersRepoImpl(this._ordersApiService);

  @override
  Future<Either<ApiErrorHandler, ListOrdersResponseModel>>
  getUserOrders() async {
    try {
      final response = await _ordersApiService.getUserOrders();
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<Either<ApiErrorHandler, GetOrderDetailsResponseModel>> getOrderDetails(
    String orderId,
  ) async {
    try {
      final response = await _ordersApiService.getOrderDetails(orderId);
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
