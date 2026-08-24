import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/features/orders/data/models/order_list_item_model.dart';
import 'package:labees_dashboard/features/orders/data/models/update_order_status_request_model.dart';
import 'package:labees_dashboard/features/orders/data/repos/orders_repo_impl.dart';
import 'package:labees_dashboard/features/orders/data/repos/vendor_orders_repo_impl.dart';
import 'package:labees_dashboard/features/orders/data/models/vendor_order_list_item_model.dart';
import 'package:labees_dashboard/features/orders/presentation/cubits/orders_state.dart';
import 'package:labees_dashboard/features/vendor/data/services/brand_service.dart';

class OrdersCubit extends Cubit<OrdersState> {
  final OrdersRepoImpl _repo;
  final VendorOrdersRepoImpl _vendorRepo;
  final BrandService _brandService;
  final TextEditingController orderNoteController = TextEditingController();

  static const int _pageSize = 20;

  /// Canonical forward order lifecycle (FR-011). Order is explicit — NOT derived
  /// from `OrderStatus.percentage`, since `cancellationRequested` (30) would
  /// otherwise sort between `preparing` (40) and corrupt the progression.
  /// `cancellationRequested` and `cancelled` are intentionally excluded.
  static const List<OrderStatus> forwardLifecycle = [
    OrderStatus.pending,
    OrderStatus.preparing,
    OrderStatus.outForDelivery,
    OrderStatus.delivered,
  ];

  /// Statuses a VENDOR may advance an order to directly from [current].
  ///
  /// Vendor-driven transitions only:
  ///  - pending   -> (accept/decline handled by dedicated actions, not here)
  ///  - preparing -> outForDelivery  ("Finished Preparing" — hands off to ShipBee)
  ///
  /// `delivered` is intentionally EXCLUDED: it is set by the system (ShipBee
  /// polling / mock driver), not the vendor. Allowing it here was the cause of
  /// the "Delivered gives failed" bug. `pending` returns empty because the
  /// vendor uses Accept/Decline (see [acceptVendorOrder]/[declineVendorOrder]).
  List<OrderStatus> forwardStatuses(OrderStatus current) {
    switch (current) {
      case OrderStatus.preparing:
        return const [OrderStatus.outForDelivery];
      default:
        return const [];
    }
  }

  /// Statuses an ADMIN may move an order to from [current] — ANY status (owner
  /// decision), including out_for_delivery and backwards out of delivered. The
  /// backend allows any transition for admins and keeps commission accounting
  /// honest (clears/re-stamps on leaving/entering delivered). Excludes the
  /// current status and the internal `cancellationRequested` (a customer-driven
  /// request state, not an admin target).
  List<OrderStatus> adminForwardStatuses(OrderStatus current) {
    return OrderStatus.values
        .where((s) => s != current && s != OrderStatus.cancellationRequested)
        .toList();
  }

  // Admin paging controller
  final PagingController<int, OrderListItemModel> pagingController =
      PagingController(firstPageKey: 1);

  // Vendor paging controller
  final PagingController<int, VendorOrderListItem>
  vendorOrdersPagingController = PagingController(firstPageKey: 1);

  String? _activeStatus;
  String? _activeSearch;
  String? _activeSort;

  String? _vendorActiveStatus;
  String? _vendorActiveSearch;
  String? _vendorActiveSort;
  bool _vendorStatusUpdateInFlight = false;

  OrdersCubit(this._repo, this._vendorRepo, this._brandService)
    : super(const OrdersState.initial()) {
    pagingController.addPageRequestListener(_fetchPage);
    vendorOrdersPagingController.addPageRequestListener(_fetchVendorPage);
  }

  // — Admin orders —

  Future<void> _fetchPage(int pageKey) async {
    final result = await _repo.getOrders(
      page: pageKey,
      limit: _pageSize,
      status: _activeStatus,
      search: _activeSearch,
      sort: _activeSort,
    );

    result.fold(
      (error) => pagingController.error =
          error.apiErrorModel.errorMessage ?? 'Failed to load orders',
      (data) {
        final isLastPage =
            (data.pagination.page ?? pageKey) >=
            (data.pagination.totalPages ?? 1);
        if (isLastPage) {
          pagingController.appendLastPage(data.orders);
        } else {
          pagingController.appendPage(data.orders, pageKey + 1);
        }
      },
    );
  }

  void fetchOrders({String? status, String? search, String? sort}) {
    _activeStatus = status;
    _activeSearch = search;
    _activeSort = sort;
    pagingController.refresh();
    pagingController.notifyPageRequestListeners(pagingController.firstPageKey);
  }

  Future<void> fetchOrderStats({String? period}) async {
    emit(const OrdersState.statsLoading());

    final result = await _repo.getOrderStats(period: period);

    result.fold(
      (error) => emit(
        OrdersState.statsError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to load order stats',
        ),
      ),
      (stats) => emit(OrdersState.statsSuccess(stats)),
    );
  }

  Future<void> fetchOrderDetail(String orderId) async {
    emit(const OrdersState.detailLoading());

    final result = await _repo.getOrderDetail(orderId);

    result.fold(
      (error) => emit(
        OrdersState.detailError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to load order details',
        ),
      ),
      (order) => emit(OrdersState.detailSuccess(order)),
    );
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    emit(const OrdersState.updateLoading());

    final result = await _repo.updateOrderStatus(
      orderId,
      UpdateOrderStatusRequestModel(status: status),
    );

    result.fold(
      (error) => emit(
        OrdersState.updateError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to update order status',
        ),
      ),
      (result) => emit(OrdersState.updateSuccess(result)),
    );
  }

  Future<void> addOrderNote(String orderId, String text) async {
    emit(const OrdersState.noteLoading());
    final result = await _repo.addOrderNote(orderId, text);
    result.fold(
      (error) => emit(
        OrdersState.noteError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to add order note',
        ),
      ),
      (_) => emit(const OrdersState.noteSuccess()),
    );
  }

  // — Vendor orders —

  Future<void> _fetchVendorPage(int pageKey) async {
    final brandId = await _brandService.ensureBrandId();
    if (brandId == null) {
      vendorOrdersPagingController.error = 'Brand not initialised';
      return;
    }

    final result = await _vendorRepo.getOrders(
      brandId,
      page: pageKey,
      limit: _pageSize,
      status: _vendorActiveStatus,
      search: _vendorActiveSearch,
      sort: _vendorActiveSort,
    );

    result.fold(
      (error) => vendorOrdersPagingController.error =
          error.apiErrorModel.errorMessage ?? 'Failed to load orders',
      (data) {
        final isLastPage =
            (data.pagination.page ?? pageKey) >=
            (data.pagination.totalPages ?? 1);
        if (isLastPage) {
          vendorOrdersPagingController.appendLastPage(data.orders);
        } else {
          vendorOrdersPagingController.appendPage(data.orders, pageKey + 1);
        }
      },
    );
  }

  void loadVendorOrders({String? status, String? search, String? sort}) {
    _vendorActiveStatus = status;
    _vendorActiveSearch = search;
    _vendorActiveSort = sort;
    vendorOrdersPagingController.refresh();
    vendorOrdersPagingController.notifyPageRequestListeners(
      vendorOrdersPagingController.firstPageKey,
    );
  }

  Future<void> loadVendorOrderDetail(String orderId) async {
    final brandId = await _brandService.ensureBrandId();
    if (brandId == null) {
      emit(
        const OrdersState.vendorOrderDetailError(
          message: 'Brand not initialised',
        ),
      );
      return;
    }

    emit(const OrdersState.vendorOrderDetailLoading());

    final result = await _vendorRepo.getOrderDetail(brandId, orderId);

    result.fold(
      (error) => emit(
        OrdersState.vendorOrderDetailError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to load order details',
        ),
      ),
      (order) => emit(OrdersState.vendorOrderDetailSuccess(order)),
    );
  }

  Future<void> updateVendorOrderStatus(
    String orderId,
    OrderStatus newStatus,
  ) async {
    // The confirmation closes before the request completes. Prevent a second
    // click from dispatching the same ShipBee transition again in that gap.
    if (_vendorStatusUpdateInFlight) return;
    _vendorStatusUpdateInFlight = true;
    try {
      await _updateVendorOrderStatus(orderId, newStatus);
    } catch (_) {
      emit(
        const OrdersState.vendorOrderStatusError(
          message: 'Failed to update order status',
        ),
      );
    } finally {
      _vendorStatusUpdateInFlight = false;
    }
  }

  Future<void> _updateVendorOrderStatus(
    String orderId,
    OrderStatus newStatus,
  ) async {
    final brandId = await _brandService.ensureBrandId();
    if (brandId == null) {
      emit(
        const OrdersState.vendorOrderStatusError(
          message: 'Brand not initialised',
        ),
      );
      return;
    }

    emit(const OrdersState.vendorOrderStatusLoading());

    final result = await _vendorRepo.updateOrderStatus(
      brandId,
      orderId,
      UpdateOrderStatusRequestModel(status: newStatus),
    );

    result.fold(
      (error) => emit(
        OrdersState.vendorOrderStatusError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to update order status',
        ),
      ),
      (_) => emit(const OrdersState.vendorOrderStatusSuccess()),
    );
  }

  /// Vendor accepts a pending order -> PREPARING.
  Future<void> acceptVendorOrder(String orderId) async {
    final brandId = await _brandService.ensureBrandId();
    if (brandId == null) {
      emit(
        const OrdersState.vendorOrderStatusError(
          message: 'Brand not initialised',
        ),
      );
      return;
    }

    emit(const OrdersState.vendorOrderStatusLoading());

    final result = await _vendorRepo.acceptOrder(brandId, orderId);

    result.fold(
      (error) => emit(
        OrdersState.vendorOrderStatusError(
          message: error.apiErrorModel.errorMessage ?? 'Failed to accept order',
        ),
      ),
      (_) => emit(const OrdersState.vendorOrderStatusSuccess()),
    );
  }

  /// Vendor declines a pending order -> CANCELLED (records optional reason).
  Future<void> declineVendorOrder(
    String orderId, {
    String? reason,
    String? comments,
  }) async {
    final brandId = await _brandService.ensureBrandId();
    if (brandId == null) {
      emit(
        const OrdersState.vendorOrderStatusError(
          message: 'Brand not initialised',
        ),
      );
      return;
    }

    emit(const OrdersState.vendorOrderStatusLoading());

    // Always send a non-empty reason. The backend's validateBody middleware
    // rejects a completely empty JSON body with 422 ("Request body is
    // required") BEFORE the (all-optional) declineOrderSchema runs — so a
    // decline with no reason must still carry a default, or it 422s.
    final result = await _vendorRepo.declineOrder(
      brandId,
      orderId,
      reason: (reason == null || reason.trim().isEmpty)
          ? 'declined_by_vendor'
          : reason.trim(),
      comments: comments,
    );

    result.fold(
      (error) => emit(
        OrdersState.vendorOrderStatusError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to decline order',
        ),
      ),
      (_) => emit(const OrdersState.vendorOrderStatusSuccess()),
    );
  }

  @override
  Future<void> close() {
    orderNoteController.dispose();
    pagingController.dispose();
    vendorOrdersPagingController.dispose();
    return super.close();
  }
}
