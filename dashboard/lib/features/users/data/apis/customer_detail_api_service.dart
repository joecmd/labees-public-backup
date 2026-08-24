import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/users/data/apis/customer_detail_api.dart';
import 'package:labees_dashboard/features/users/data/models/customer_activity_model.dart';
import 'package:labees_dashboard/features/users/data/models/customer_detail_model.dart';
import 'package:labees_dashboard/features/users/data/models/customer_list_item_model.dart';
import 'package:labees_dashboard/features/users/data/models/customer_order_summary_model.dart';
import 'package:labees_dashboard/features/users/data/models/customer_stats_model.dart';
import 'package:labees_dashboard/features/users/data/models/update_customer_request_model.dart';
import 'package:retrofit/retrofit.dart';

part 'customer_detail_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class CustomerDetailApiService {
  factory CustomerDetailApiService(Dio dio, {String baseUrl}) =
      _CustomerDetailApiService;

  @GET(CustomerDetailApi.customers)
  Future<CustomerListApiResponse> getCustomers({
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('search') String? search,
    @Query('sort') String? sort,
    @Query('order') String? order,
  });

  @GET(CustomerDetailApi.customerDetail)
  Future<CustomerDetailApiResponse> getCustomerDetail(
    @Path('customerId') String customerId,
  );

  @GET(CustomerDetailApi.customerStats)
  Future<CustomerStatsApiResponse> getCustomerStats(
    @Path('customerId') String customerId,
  );

  @GET(CustomerDetailApi.customerOrders)
  Future<CustomerOrdersApiResponse> getCustomerOrders(
    @Path('customerId') String customerId, {
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('status') String? status,
    @Query('search') String? search,
  });

  @GET(CustomerDetailApi.customerActivity)
  Future<CustomerActivityApiResponse> getCustomerActivity(
    @Path('customerId') String customerId, {
    @Query('page') required int page,
    @Query('limit') required int limit,
  });

  @PUT(CustomerDetailApi.updateCustomer)
  Future<void> updateCustomer(
    @Path('customerId') String customerId,
    @Body() UpdateCustomerRequestModel body,
  );

  @DELETE(CustomerDetailApi.deleteCustomer)
  Future<void> deleteCustomer(@Path('customerId') String customerId);
}
