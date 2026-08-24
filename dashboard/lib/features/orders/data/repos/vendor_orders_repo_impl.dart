import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/orders/data/apis/vendor_orders_api_service.dart';
import 'package:labees_dashboard/features/orders/data/models/decline_order_request_model.dart';
import 'package:labees_dashboard/features/orders/data/models/update_order_status_request_model.dart';
import 'package:labees_dashboard/features/orders/data/models/update_order_status_response_model.dart';
import 'package:labees_dashboard/features/orders/data/models/vendor_order_detail_model.dart';
import 'package:labees_dashboard/features/orders/data/models/vendor_order_list_item_model.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class VendorOrdersRepoImpl {
  final VendorOrdersApiService _apiService;

  VendorOrdersRepoImpl(this._apiService);

  Future<Either<ApiErrorHandler, VendorOrdersListData>> getOrders(
    String brandId, {
    required int page,
    required int limit,
    String? status,
    String? search,
    String? sort,
  }) async {
    try {
      final response = await _apiService.getOrders(
        brandId,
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

  Future<Either<ApiErrorHandler, VendorOrderDetailModel>> getOrderDetail(
    String brandId,
    String orderId,
  ) async {
    try {
      final response = await _apiService.getOrderDetail(brandId, orderId);
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, UpdateOrderStatusResponseModel>>
  updateOrderStatus(
    String brandId,
    String orderId,
    UpdateOrderStatusRequestModel body,
  ) async {
    try {
      final response =
          await _apiService.updateOrderStatus(brandId, orderId, body);
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, UpdateOrderStatusResponseModel>> acceptOrder(
    String brandId,
    String orderId,
  ) async {
    try {
      final response = await _apiService.acceptOrder(brandId, orderId);
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, UpdateOrderStatusResponseModel>> declineOrder(
    String brandId,
    String orderId, {
    String? reason,
    String? comments,
  }) async {
    try {
      final response = await _apiService.declineOrder(
        brandId,
        orderId,
        DeclineOrderRequestModel(reason: reason, comments: comments),
      );
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
