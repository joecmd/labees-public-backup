import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/orders/data/models/get_order_details_response_model.dart';
import 'package:labees/features/orders/data/models/list_orders_response_model.dart';
import 'package:labees/features/orders/domain/repos/orders_repo.dart';

class FakeOrdersRepo implements OrdersRepo {
  ListOrdersResponseModel? userOrdersResponse;
  GetOrderDetailsResponseModel? orderDetailsResponse;
  ApiErrorHandler? error;

  @override
  Future<Either<ApiErrorHandler, ListOrdersResponseModel>> getUserOrders() async {
    if (error != null) return Left(error!);
    return Right(userOrdersResponse!);
  }

  @override
  Future<Either<ApiErrorHandler, GetOrderDetailsResponseModel>> getOrderDetails(
    String orderId,
  ) async {
    if (error != null) return Left(error!);
    return Right(orderDetailsResponse!);
  }
}
