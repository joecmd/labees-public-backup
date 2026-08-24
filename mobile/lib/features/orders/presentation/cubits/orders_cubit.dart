import 'package:labees/core/cubits/safe_cubit.dart';

import '../../domain/usecases/get_order_details_usecase.dart';
import '../../domain/usecases/get_user_orders_usecase.dart';
import 'orders_state.dart';

class OrdersCubit extends SafeCubit<OrdersState> {
  final GetUserOrdersUsecase _getUserOrdersUsecase;
  final GetOrderDetailsUsecase _getOrderDetailsUsecase;

  OrdersCubit(this._getUserOrdersUsecase, this._getOrderDetailsUsecase)
    : super(const OrdersState.initial());

  Future<void> getUserOrders() async {
    emit(const OrdersState.ordersLoading());

    final result = await _getUserOrdersUsecase();

    result.fold(
      (error) => emit(
        OrdersState.ordersError(
          error.apiErrorModel.errorMessage ?? 'Failed to load orders',
        ),
      ),
      (data) => emit(OrdersState.ordersSuccess(data)),
    );
  }

  Future<void> getOrderDetails(String orderId) async {
    emit(const OrdersState.orderDetailsLoading());

    final result = await _getOrderDetailsUsecase(orderId);

    result.fold(
      (error) => emit(
        OrdersState.orderDetailsError(
          error.apiErrorModel.errorMessage ?? 'Failed to load order details',
        ),
      ),
      (data) => emit(OrdersState.orderDetailsSuccess(data)),
    );
  }
}
