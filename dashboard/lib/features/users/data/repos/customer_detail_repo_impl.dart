import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/users/data/apis/customer_detail_api_service.dart';
import 'package:labees_dashboard/features/users/data/models/customer_activity_model.dart';
import 'package:labees_dashboard/features/users/data/models/customer_detail_model.dart';
import 'package:labees_dashboard/features/users/data/models/customer_list_item_model.dart';
import 'package:labees_dashboard/features/users/data/models/customer_order_summary_model.dart';
import 'package:labees_dashboard/features/users/data/models/customer_stats_model.dart';
import 'package:labees_dashboard/features/users/data/models/update_customer_request_model.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class CustomerDetailRepoImpl {
  final CustomerDetailApiService _apiService;

  CustomerDetailRepoImpl(this._apiService);

  Future<Either<ApiErrorHandler, CustomerListData>> getCustomers({
    int page = 1,
    int limit = 20,
    String? search,
    String? sort,
    String? order,
  }) async {
    try {
      final response = await _apiService.getCustomers(
        page: page,
        limit: limit,
        search: search,
        sort: sort,
        order: order,
      );
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, CustomerDetailModel>> getCustomerDetail(
    String customerId,
  ) async {
    try {
      final response = await _apiService.getCustomerDetail(customerId);
      return Right(response.data!.customer!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, CustomerStatsModel>> getCustomerStats(
    String customerId,
  ) async {
    try {
      final response = await _apiService.getCustomerStats(customerId);
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, CustomerOrdersData>> getCustomerOrders(
    String customerId, {
    int page = 1,
    int limit = 20,
    String? status,
    String? search,
  }) async {
    try {
      final response = await _apiService.getCustomerOrders(
        customerId,
        page: page,
        limit: limit,
        status: status,
        search: search,
      );
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, List<CustomerActivityModel>>>
  getCustomerActivity(String customerId, {int page = 1, int limit = 50}) async {
    try {
      final response = await _apiService.getCustomerActivity(
        customerId,
        page: page,
        limit: limit,
      );
      return Right(response.data?.activities ?? []);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, void>> updateCustomer(
    String customerId,
    UpdateCustomerRequestModel request,
  ) async {
    try {
      await _apiService.updateCustomer(customerId, request);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, void>> deleteCustomer(
    String customerId,
  ) async {
    try {
      await _apiService.deleteCustomer(customerId);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
