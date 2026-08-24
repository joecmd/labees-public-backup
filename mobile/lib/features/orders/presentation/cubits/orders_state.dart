import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/models/get_order_details_response_model.dart';
import '../../data/models/list_orders_response_model.dart';

part 'orders_state.freezed.dart';

@freezed
class OrdersState with _$OrdersState {
  const factory OrdersState.initial() = _Initial;

  const factory OrdersState.ordersLoading() = _OrdersLoading;
  const factory OrdersState.ordersSuccess(ListOrdersResponseModel data) =
      _OrdersSuccess;
  const factory OrdersState.ordersError(String message) = _OrdersError;

  const factory OrdersState.orderDetailsLoading() = _OrderDetailsLoading;
  const factory OrdersState.orderDetailsSuccess(
    GetOrderDetailsResponseModel data,
  ) = _OrderDetailsSuccess;
  const factory OrdersState.orderDetailsError(String message) =
      _OrderDetailsError;
}
