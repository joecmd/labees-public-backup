import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/core/network/models/pagination_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_detail_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_stats_model.dart';
import 'package:labees_dashboard/features/orders/data/models/update_order_status_response_model.dart';
import 'package:labees_dashboard/features/orders/data/models/vendor_order_detail_model.dart';
import 'package:labees_dashboard/features/orders/data/models/vendor_order_list_item_model.dart';

part 'orders_state.freezed.dart';

@freezed
sealed class OrdersState with _$OrdersState {
  const factory OrdersState.initial() = _Initial;

  // — Order Stats —
  const factory OrdersState.statsLoading() = OrdersStatsLoading;
  const factory OrdersState.statsSuccess(OrderStatsModel stats) =
      OrdersStatsSuccess;
  const factory OrdersState.statsError({required String message}) =
      OrdersStatsError;

  // — Order Detail (admin) —
  const factory OrdersState.detailLoading() = OrderDetailLoading;
  const factory OrdersState.detailSuccess(OrderDetailModel order) =
      OrderDetailSuccess;
  const factory OrdersState.detailError({required String message}) =
      OrderDetailError;

  // — Update Order Status (admin) —
  const factory OrdersState.updateLoading() = OrderUpdateLoading;
  const factory OrdersState.updateSuccess(UpdateOrderStatusResponseModel result) =
      OrderUpdateSuccess;
  const factory OrdersState.updateError({required String message}) =
      OrderUpdateError;

  // — Internal note (admin) —
  const factory OrdersState.noteLoading() = OrderNoteLoading;
  const factory OrdersState.noteSuccess() = OrderNoteSuccess;
  const factory OrdersState.noteError({required String message}) =
      OrderNoteError;

  // — Vendor Orders List —
  const factory OrdersState.vendorOrdersLoading() = VendorOrdersLoading;
  const factory OrdersState.vendorOrdersSuccess(
    List<VendorOrderListItem> orders,
    PaginationModel pagination,
  ) = VendorOrdersSuccess;
  const factory OrdersState.vendorOrdersError({required String message}) =
      VendorOrdersError;

  // — Vendor Order Detail —
  const factory OrdersState.vendorOrderDetailLoading() =
      VendorOrderDetailLoading;
  const factory OrdersState.vendorOrderDetailSuccess(
    VendorOrderDetailModel order,
  ) = VendorOrderDetailSuccess;
  const factory OrdersState.vendorOrderDetailError({required String message}) =
      VendorOrderDetailError;

  // — Vendor Order Status Update —
  const factory OrdersState.vendorOrderStatusLoading() =
      VendorOrderStatusLoading;
  const factory OrdersState.vendorOrderStatusSuccess() =
      VendorOrderStatusSuccess;
  const factory OrdersState.vendorOrderStatusError({required String message}) =
      VendorOrderStatusError;
}
