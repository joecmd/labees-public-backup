import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/orders/data/apis/orders_api.dart';
import 'package:labees_dashboard/features/orders/data/models/order_detail_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_list_item_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_stats_model.dart';
import 'package:labees_dashboard/features/orders/data/models/update_order_status_request_model.dart';
import 'package:labees_dashboard/features/orders/data/models/update_order_status_response_model.dart';
import 'package:retrofit/retrofit.dart';

part 'orders_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class OrdersApiService {
  factory OrdersApiService(Dio dio, {String baseUrl}) = _OrdersApiService;

  @GET(OrdersApi.orders)
  Future<OrdersListApiResponse> getOrders({
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('status') String? status,
    @Query('search') String? search,
    @Query('sort') String? sort,
  });

  @GET(OrdersApi.orderStats)
  Future<OrderStatsApiResponse> getOrderStats({
    @Query('period') String? period,
  });

  @GET(OrdersApi.orderDetail)
  Future<OrderDetailApiResponse> getOrderDetail(
    @Path('orderId') String orderId,
  );

  @PATCH(OrdersApi.updateOrderStatus)
  Future<UpdateOrderStatusApiResponse> updateOrderStatus(
    @Path('orderId') String orderId,
    @Body() UpdateOrderStatusRequestModel body,
  );

  @POST(OrdersApi.addOrderNote)
  Future<void> addOrderNote(
    @Path('orderId') String orderId,
    @Body() Map<String, dynamic> body,
  );
}
