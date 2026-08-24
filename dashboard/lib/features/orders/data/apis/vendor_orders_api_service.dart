import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/orders/data/apis/vendor_orders_api.dart';
import 'package:labees_dashboard/features/orders/data/models/decline_order_request_model.dart';
import 'package:labees_dashboard/features/orders/data/models/update_order_status_request_model.dart';
import 'package:labees_dashboard/features/orders/data/models/update_order_status_response_model.dart';
import 'package:labees_dashboard/features/orders/data/models/vendor_order_detail_model.dart';
import 'package:labees_dashboard/features/orders/data/models/vendor_order_list_item_model.dart';
import 'package:retrofit/retrofit.dart';

part 'vendor_orders_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class VendorOrdersApiService {
  factory VendorOrdersApiService(Dio dio, {String baseUrl}) =
      _VendorOrdersApiService;

  @GET(VendorOrdersApi.vendorOrders)
  Future<VendorOrdersListApiResponse> getOrders(
    @Path('brandId') String brandId, {
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('status') String? status,
    @Query('search') String? search,
    @Query('sort') String? sort,
  });

  @GET(VendorOrdersApi.vendorOrderDetail)
  Future<VendorOrderDetailApiResponse> getOrderDetail(
    @Path('brandId') String brandId,
    @Path('orderId') String orderId,
  );

  @PATCH(VendorOrdersApi.vendorOrderStatus)
  Future<UpdateOrderStatusApiResponse> updateOrderStatus(
    @Path('brandId') String brandId,
    @Path('orderId') String orderId,
    @Body() UpdateOrderStatusRequestModel body,
  );

  @POST(VendorOrdersApi.vendorOrderAccept)
  Future<UpdateOrderStatusApiResponse> acceptOrder(
    @Path('brandId') String brandId,
    @Path('orderId') String orderId,
  );

  @POST(VendorOrdersApi.vendorOrderDecline)
  Future<UpdateOrderStatusApiResponse> declineOrder(
    @Path('brandId') String brandId,
    @Path('orderId') String orderId,
    @Body() DeclineOrderRequestModel body,
  );
}
