import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/orders/data/apis/orders_api_service.dart';
import 'package:labees_dashboard/features/orders/data/models/order_detail_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_list_item_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_stats_model.dart';
import 'package:labees_dashboard/features/orders/data/models/update_order_status_request_model.dart';
import 'package:labees_dashboard/features/orders/data/models/update_order_status_response_model.dart';

// Domain layer omitted: pure pass-through
class OrdersRepoImpl {
  final OrdersApiService _apiService;

  OrdersRepoImpl(this._apiService);

  Future<Either<ApiErrorHandler, OrdersListResponseModel>> getOrders({
    required int page,
    required int limit,
    String? status,
    String? search,
    String? sort,
  }) async {
    try {
      final response = await _apiService.getOrders(
        page: page,
        limit: limit,
        status: status,
        search: search,
        sort: sort,
      );
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, OrderStatsModel>> getOrderStats({
    String? period,
  }) async {
    try {
      final response = await _apiService.getOrderStats(period: period);
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, OrderDetailModel>> getOrderDetail(
    String orderId,
  ) async {
    try {
      final response = await _apiService.getOrderDetail(orderId);
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, UpdateOrderStatusResponseModel>>
  updateOrderStatus(String orderId, UpdateOrderStatusRequestModel body) async {
    try {
      final response = await _apiService.updateOrderStatus(orderId, body);
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, void>> addOrderNote(
    String orderId,
    String text,
  ) async {
    try {
      await _apiService.addOrderNote(orderId, {'text': text.trim()});
      return const Right(null);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }
}
