import 'package:dio/dio.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:retrofit/retrofit.dart';

import 'orders_api_constants.dart';
import '../models/get_order_details_response_model.dart';
import '../models/list_orders_response_model.dart';

part 'orders_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class OrdersApiService {
  factory OrdersApiService(Dio dio, {String? baseUrl}) = _OrdersApiService;

  @GET(OrdersApiConstants.getUserOrders)
  Future<ListOrdersResponseModel> getUserOrders();

  @GET(OrdersApiConstants.getOrderDetails)
  Future<GetOrderDetailsResponseModel> getOrderDetails(
    @Path('orderId') String orderId,
  );
}
