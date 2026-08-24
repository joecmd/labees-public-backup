import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/orders/data/models/order_detail_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_item_model.dart';
import 'package:labees_dashboard/features/orders/data/models/vendor_order_detail_model.dart';
import 'package:labees_dashboard/features/orders/presentation/cubits/orders_cubit.dart';
import 'package:labees_dashboard/features/orders/presentation/cubits/orders_state.dart';
import 'package:labees_dashboard/features/orders/presentation/widgets/admin_order_operations.dart';
import 'package:labees_dashboard/features/orders/presentation/widgets/order_details_widgets.dart';
import 'package:labees_dashboard/features/orders/presentation/widgets/order_progress_timeline.dart';
import 'package:labees_dashboard/features/orders/presentation/widgets/ready_for_delivery_confirmation.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String? orderId;
  final bool isVendorOrder;

  const OrderDetailsScreen({
    super.key,
    this.orderId,
    this.isVendorOrder = false,
  });

  static const String routePath = '/vendor/orders/details';

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.orderId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.isVendorOrder) {
          context.read<OrdersCubit>().loadVendorOrderDetail(widget.orderId!);
        } else {
          context.read<OrdersCubit>().fetchOrderDetail(widget.orderId!);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.orderId == null) {
      return _buildStaticVendorView(context);
    }

    return BlocListener<OrdersCubit, OrdersState>(
      listenWhen: (_, curr) => curr.maybeWhen(
        updateSuccess: (_) => !widget.isVendorOrder,
        updateError: (_) => !widget.isVendorOrder,
        noteSuccess: () => !widget.isVendorOrder,
        noteError: (_) => !widget.isVendorOrder,
        vendorOrderStatusSuccess: () => widget.isVendorOrder,
        vendorOrderStatusError: (_) => widget.isVendorOrder,
        orElse: () => false,
      ),
      listener: (context, state) {
        state.whenOrNull(
          updateSuccess: (order) {
            AppNotifications.showSuccess(
              context,
              'Order status updated successfully.',
            );
            context.read<OrdersCubit>().fetchOrderDetail(widget.orderId!);
          },
          updateError: (message) =>
              AppNotifications.showError(context, message),
          noteSuccess: () {
            context.read<OrdersCubit>().orderNoteController.clear();
            AppNotifications.showSuccess(context, 'orders.note_added'.tr());
            context.read<OrdersCubit>().fetchOrderDetail(widget.orderId!);
          },
          noteError: (message) => AppNotifications.showError(context, message),
          vendorOrderStatusSuccess: () {
            AppNotifications.showSuccess(
              context,
              'Order status updated successfully.',
            );
            context.read<OrdersCubit>().loadVendorOrderDetail(widget.orderId!);
          },
          vendorOrderStatusError: (message) =>
              AppNotifications.showError(context, message),
        );
      },
      child: BlocBuilder<OrdersCubit, OrdersState>(
        buildWhen: (_, curr) => curr.maybeWhen(
          detailLoading: () => !widget.isVendorOrder,
          detailSuccess: (_) => !widget.isVendorOrder,
          detailError: (_) => !widget.isVendorOrder,
          updateLoading: () => !widget.isVendorOrder,
          vendorOrderDetailLoading: () => widget.isVendorOrder,
          vendorOrderDetailSuccess: (_) => widget.isVendorOrder,
          vendorOrderDetailError: (_) => widget.isVendorOrder,
          orElse: () => false,
        ),
        builder: (context, state) {
          if (widget.isVendorOrder) {
            return state.maybeWhen(
              vendorOrderDetailLoading: () => const Scaffold(
                backgroundColor: Colors.white,
                body: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
              ),
              vendorOrderDetailError: (message) => Scaffold(
                backgroundColor: Colors.white,
                body: Center(
                  child: ErrorRetryWidget(
                    message: message,
                    onRetry: () => context
                        .read<OrdersCubit>()
                        .loadVendorOrderDetail(widget.orderId!),
                  ),
                ),
              ),
              vendorOrderDetailSuccess: (order) =>
                  _buildVendorOrderDetail(context, order),
              orElse: () => const Scaffold(
                backgroundColor: Colors.white,
                body: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
              ),
            );
          }

          return state.maybeWhen(
            detailLoading: () => const Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: CircularProgressIndicator(
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
            ),
            detailError: (message) => Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: ErrorRetryWidget(
                  message: message,
                  onRetry: () => context.read<OrdersCubit>().fetchOrderDetail(
                    widget.orderId!,
                  ),
                ),
              ),
            ),
            detailSuccess: (order) => _buildOrderDetail(context, order),
            updateLoading: () => const Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: CircularProgressIndicator(
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
            ),
            orElse: () => const Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: CircularProgressIndicator(
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderDetail(BuildContext context, OrderDetailModel order) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 32.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Breadcrumbs ─────────────────────────────────────────────
            Row(
              children: [
                Text(
                  'Orders',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 16.sp,
                    fontWeight: FontWeightHelper.medium,
                    color: AppColors.greyBlueColor,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Text(
                    '/',
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 16.sp,
                      fontWeight: FontWeightHelper.medium,
                      color: AppColors.greyBlueColor,
                    ),
                  ),
                ),
                Text(
                  order.trackingId,
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 16.sp,
                    fontWeight: FontWeightHelper.medium,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
              ],
            ),
            Gap(24.h),

            // ── Header ──────────────────────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    order.trackingId,
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.changa,
                      fontSize: 32.sp,
                      fontWeight: FontWeightHelper.bold,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                ),
                AdminOrderHeaderActions(order: order),
              ],
            ),
            Gap(4.h),
            Text(
              'Placed on ${_formatDateTime(order.createdAt)}',
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 14.sp,
                fontWeight: FontWeightHelper.regular,
                color: AppColors.greyBlueColor,
              ),
            ),
            Gap(24.h),

            // ── Order Status Bar ────────────────────────────────────────
            buildSectionTitle('Order Status'),
            OrderProgressTimeline(currentStatus: order.status),
            Gap(16.h),

            // ── Customer Information ────────────────────────────────────
            buildSectionTitle('Customer Information'),
            InfoRowContainer(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: InfoCell(
                      label: 'Customer Name',
                      value: order.customer.fullName,
                    ),
                  ),
                  Expanded(
                    child: InfoCell(
                      label: 'Phone Number',
                      value: order.customer.phone ?? '—',
                    ),
                  ),
                ],
              ),
            ),
            InfoRowContainer(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: InfoCell(
                      label: 'Email',
                      value: order.customer.email,
                    ),
                  ),
                  Expanded(
                    child: InfoCell(
                      label: 'Delivery Address',
                      value:
                          '${order.shippingAddress.street}, ${order.shippingAddress.city}, ${order.shippingAddress.country}',
                    ),
                  ),
                ],
              ),
            ),
            if (order.estimatedDeliveryDate != null)
              InfoRowContainer(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: InfoCell(
                        label: 'orders.expected_delivery'.tr(),
                        value: DateFormat(
                          'dd MMMM yyyy',
                        ).format(order.estimatedDeliveryDate!.toLocal()),
                      ),
                    ),
                    const Expanded(child: SizedBox()),
                  ],
                ),
              ),
            Gap(16.h),

            // ── Order Items ──────────────────────────────────────────────
            buildSectionTitle('Order Items'),
            _OrderItemsTable(
              items: order.items,
              subtotal: order.subtotal,
              shippingCost: order.shippingCost,
              freeShippingCouponCode: order.freeShippingCouponCode,
              total: order.total,
            ),
            Gap(16.h),
            AdminOrderNotes(orderId: order.id, notes: order.adminNotes),
            Gap(48.h),

            // ── Bottom Action Row ─────────────────────────────────────────
            _OrderActionRow(
              orderId: widget.orderId!,
              currentStatus: order.status,
            ),
            Gap(48.h),
          ],
        ),
      ),
    );
  }

  Widget _buildVendorOrderDetail(
    BuildContext context,
    VendorOrderDetailModel order,
  ) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 32.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Breadcrumbs ─────────────────────────────────────────────
            Row(
              children: [
                Text(
                  'Orders',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 16.sp,
                    fontWeight: FontWeightHelper.medium,
                    color: AppColors.greyBlueColor,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Text(
                    '/',
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 16.sp,
                      fontWeight: FontWeightHelper.medium,
                      color: AppColors.greyBlueColor,
                    ),
                  ),
                ),
                Text(
                  order.trackingId,
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 16.sp,
                    fontWeight: FontWeightHelper.medium,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
              ],
            ),
            Gap(24.h),

            // ── Header ──────────────────────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    order.trackingId,
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.changa,
                      fontSize: 32.sp,
                      fontWeight: FontWeightHelper.bold,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                ),
                VendorOrderHeaderActions(order: order),
              ],
            ),
            Gap(4.h),
            Text(
              'Placed on ${_formatDateTime(order.createdAt)}',
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 14.sp,
                fontWeight: FontWeightHelper.regular,
                color: AppColors.greyBlueColor,
              ),
            ),
            Gap(24.h),

            // ── Order Status Bar ────────────────────────────────────────
            buildSectionTitle('Order Status'),
            OrderProgressTimeline(currentStatus: order.status),
            Gap(16.h),

            // ── Bill To / Deliver To ────────────────────────────────────
            buildSectionTitle('orders.bill_to'.tr()),
            InfoRowContainer(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: InfoCell(
                      label: 'Customer Name',
                      value: order.customer.fullName,
                    ),
                  ),
                  Expanded(
                    child: InfoCell(
                      label: 'Phone Number',
                      value: order.customer.phone ?? '—',
                    ),
                  ),
                ],
              ),
            ),
            InfoRowContainer(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: InfoCell(
                      label: 'Email',
                      value: order.customer.email,
                    ),
                  ),
                  Expanded(
                    child: InfoCell(
                      label: 'orders.deliver_to'.tr(),
                      value:
                          '${order.shippingAddress.street}, ${order.shippingAddress.city}, ${order.shippingAddress.country}',
                    ),
                  ),
                ],
              ),
            ),
            Gap(16.h),
            Text(
              '${order.shippingAddress.street}, ${order.shippingAddress.city}, ${order.shippingAddress.country}',
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 16.sp,
                fontWeight: FontWeightHelper.regular,
                color: AppColors.mainDarkBlueColor,
              ),
            ),
            Gap(16.h),

            // ── Order Items ──────────────────────────────────────────────
            buildSectionTitle('Order Items'),
            _OrderItemsTable(
              items: order.items,
              subtotal: order.subtotal,
              shippingCost: order.shippingCost,
              freeShippingCouponCode: order.freeShippingCouponCode,
              total: order.total,
            ),
            Gap(48.h),

            // ── Bottom Action Row ─────────────────────────────────────────
            _OrderActionRow(
              orderId: widget.orderId!,
              currentStatus: order.status,
              isVendorOrder: true,
            ),
            Gap(48.h),
          ],
        ),
      ),
    );
  }

  // Vendor route uses this screen without an orderId — keep static layout intact
  Widget _buildStaticVendorView(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 32.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Orders',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 16.sp,
                    fontWeight: FontWeightHelper.medium,
                    color: AppColors.greyBlueColor,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Text(
                    '/',
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 16.sp,
                      fontWeight: FontWeightHelper.medium,
                      color: AppColors.greyBlueColor,
                    ),
                  ),
                ),
                Text(
                  'Order #2451',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 16.sp,
                    fontWeight: FontWeightHelper.medium,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
              ],
            ),
            Gap(24.h),
            Text(
              'Order #2451',
              style: TextStyle(
                fontFamily: FontFamilyHelper.changa,
                fontSize: 32.sp,
                fontWeight: FontWeightHelper.bold,
                color: AppColors.mainDarkBlueColor,
              ),
            ),
            Gap(4.h),
            Text(
              'Placed on July 26, 2024, 10:30 AM',
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 14.sp,
                fontWeight: FontWeightHelper.regular,
                color: AppColors.greyBlueColor,
              ),
            ),
            Gap(24.h),
            buildSectionTitle('Order Status'),
            OrderProgressTimeline(currentStatus: OrderStatus.pending),
            Gap(16.h),
            buildSectionTitle('Customer Information'),
            InfoRowContainer(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: InfoCell(
                      label: 'Customer Name',
                      value: 'Sophia Carter',
                    ),
                  ),
                  const Expanded(
                    child: InfoCell(
                      label: 'Phone Number',
                      value: '+1 (555) 123-4567',
                    ),
                  ),
                ],
              ),
            ),
            InfoRowContainer(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: InfoCell(
                      label: 'Email',
                      value: 'sophia.carter@email.com',
                    ),
                  ),
                  const Expanded(
                    child: InfoCell(
                      label: 'Delivery Address',
                      value: '123 Maple Street, Anytown, USA',
                    ),
                  ),
                ],
              ),
            ),
            const OrderItemsTable(),
            Gap(48.h),
            const OrderDetailsActionRow(),
            Gap(48.h),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final hour = dt.hour > 12 ? dt.hour - 12 : dt.hour;
    final amPm = dt.hour >= 12 ? 'PM' : 'AM';
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}, $hour:$minute $amPm';
  }
}

// ── Live order items table ─────────────────────────────────────────────────────

class _OrderItemsTable extends StatelessWidget {
  final List<OrderItemModel> items;
  final double subtotal;
  final double shippingCost;
  final String? freeShippingCouponCode;
  final double total;

  const _OrderItemsTable({
    required this.items,
    required this.subtotal,
    required this.shippingCost,
    this.freeShippingCouponCode,
    required this.total,
  });

  static TextStyle get _cellStyle => TextStyle(
    fontFamily: FontFamilyHelper.cairo,
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.regular,
    color: AppColors.greyBlueColor,
  );

  static Widget _textCell(String text) => Padding(
    padding: EdgeInsets.symmetric(vertical: 24.h),
    child: Text(text, style: _cellStyle),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...items.map((item) => _buildItemRow(item)),
        Gap(24.h),
        InfoRowContainer(
          child: Row(
            children: [
              Expanded(
                child: InfoCell(
                  label: 'Subtotal',
                  value: '${subtotal.toStringAsFixed(2)} QAR',
                ),
              ),
              Expanded(
                child: InfoCell(
                  // FR-031: renamed 'Shipping Fee' → 'Shipping Cost' to match shippingCost field
                  label: 'Shipping Cost',
                  value: '${shippingCost.toStringAsFixed(2)} QAR',
                ),
              ),
            ],
          ),
        ),
        InfoRowContainer(
          child: Row(
            children: [
              Expanded(
                child: InfoCell(
                  label: freeShippingCouponCode == null
                      ? 'Shipping Coupon'
                      : 'Free Shipping Code',
                  value: freeShippingCouponCode ?? '—',
                ),
              ),
              Expanded(
                child: InfoCell(
                  label: 'Total',
                  value: '${total.toStringAsFixed(2)} QAR',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildItemRow(OrderItemModel item) {
    final measurements = item.measurements;
    final measurementValues = measurements?.values ?? const <String, String>{};
    final notes = measurements?.notes?.trim();
    final hasMeasurements =
        measurements != null &&
        (measurementValues.isNotEmpty || (notes?.isNotEmpty ?? false));

    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFEFEFEF), width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Product thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: item.product.imagePath != null
                    ? CachedNetworkImage(
                        imageUrl: item.product.imagePath!,
                        width: 40.w,
                        height: 40.w,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => Container(
                          width: 40.w,
                          height: 40.w,
                          color: AppColors.greyColor.withValues(alpha: 0.2),
                        ),
                        errorWidget: (_, _, _) => Container(
                          width: 40.w,
                          height: 40.w,
                          color: AppColors.greyColor.withValues(alpha: 0.2),
                        ),
                      )
                    : Container(
                        width: 40.w,
                        height: 40.w,
                        color: AppColors.greyColor.withValues(alpha: 0.2),
                      ),
              ),
              SizedBox(width: 12.w),
              Expanded(flex: 3, child: _textCell(item.product.name)),
              Expanded(
                flex: 2,
                child: _textCell(item.variantDetails?.color ?? '—'),
              ),
              Expanded(
                flex: 2,
                child: _textCell(item.variantDetails?.size ?? '—'),
              ),
              Expanded(flex: 2, child: _textCell(item.quantity.toString())),
              Expanded(
                flex: 2,
                child: _textCell(
                  '${item.priceAtPurchase.toStringAsFixed(2)} QAR',
                ),
              ),
              Expanded(
                flex: 2,
                child: _textCell('${item.lineTotal.toStringAsFixed(2)} QAR'),
              ),
            ],
          ),
          if (hasMeasurements) ...[
            Gap(12.h),
            Padding(
              padding: EdgeInsetsDirectional.only(start: 52.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'orders.measurements'.tr(),
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 14.sp,
                      fontWeight: FontWeightHelper.bold,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                  Gap(8.h),
                  Wrap(
                    spacing: 24.w,
                    runSpacing: 12.h,
                    children: [
                      ...measurementValues.entries.map(
                        (entry) => SizedBox(
                          width: 180.w,
                          child: InfoCell(label: entry.key, value: entry.value),
                        ),
                      ),
                      if (notes?.isNotEmpty ?? false)
                        SizedBox(
                          width: 260.w,
                          child: InfoCell(
                            label: 'orders.measurement_notes'.tr(),
                            value: notes!,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Action row with update/reject ─────────────────────────────────────────────

class _OrderActionRow extends StatelessWidget {
  final String orderId;
  final OrderStatus currentStatus;
  final bool isVendorOrder;

  const _OrderActionRow({
    required this.orderId,
    required this.currentStatus,
    this.isVendorOrder = false,
  });

  @override
  Widget build(BuildContext context) {
    // A pending VENDOR order is accepted or declined (not "updated"). This is the
    // entry point of the order flow — see READ-FIRST/00-PROJECT-VISION.md §3.
    if (isVendorOrder && currentStatus == OrderStatus.pending) {
      return _buildAcceptDeclineRow(context);
    }

    // FR-011..FR-014: derive controls from the lifecycle position.
    // Admins may move to ANY status (including from out_for_delivery / backwards
    // out of delivered); vendors keep the restricted forward-only flow.
    final cubit = context.read<OrdersCubit>();
    final forwardStatuses = isVendorOrder
        ? cubit.forwardStatuses(currentStatus)
        : cubit.adminForwardStatuses(currentStatus);
    final isDelivered = currentStatus == OrderStatus.delivered;
    final isCancelled = currentStatus == OrderStatus.cancelled;

    // Vendor: hide "Update" when delivered/cancelled or nothing to advance to.
    // Admin: always show "Update" (any transition allowed) as long as there is
    // a target status available.
    final showUpdate = isVendorOrder
        ? (forwardStatuses.isNotEmpty && !isDelivered && !isCancelled)
        : forwardStatuses.isNotEmpty;
    final isReadyForDeliveryAction =
        isVendorOrder &&
        currentStatus == OrderStatus.preparing &&
        forwardStatuses.contains(OrderStatus.outForDelivery);
    // Hide "Cancel Order" when delivered (FR-014) or already cancelled (FR-013).
    // For a VENDOR, cancelling is only allowed while the order is still pending
    // (handled above by the Accept/Decline row). Once the vendor has accepted
    // (preparing and beyond), they can no longer cancel — post-acceptance
    // cancellation goes through the customer's cancellation-request flow.
    final showCancel = !isDelivered && !isCancelled && !isVendorOrder;

    if (!showUpdate && !showCancel) return const SizedBox.shrink();

    return Row(
      children: [
        if (showUpdate) ...[
          AppTextButton(
            text: isReadyForDeliveryAction
                ? 'vendor_orders.mark_out_for_delivery'.tr()
                : 'orders.update_order_status'.tr(),
            onPressed: () async {
              if (isReadyForDeliveryAction) {
                await _requestStatusUpdate(context, OrderStatus.outForDelivery);
                return;
              }
              _showUpdateStatusDialog(context, forwardStatuses);
            },
            borderRadius: 8.r,
            buttonMinSize: const Size(0, 0),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            textStyle: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 14.sp,
              fontWeight: FontWeightHelper.bold,
              color: Colors.white,
            ),
          ),
          if (showCancel) Gap(12.w),
        ],
        if (showCancel)
          AppTextButton(
            // FR-010: "Reject Order" → "Cancel Order" (handler unchanged).
            text: 'orders.cancel_order'.tr(),
            onPressed: () => isVendorOrder
                ? context.read<OrdersCubit>().updateVendorOrderStatus(
                    orderId,
                    OrderStatus.cancelled,
                  )
                : context.read<OrdersCubit>().updateOrderStatus(
                    orderId,
                    OrderStatus.cancelled,
                  ),
            backgroundColor: const Color(0xFFEFEFEF),
            borderRadius: 8.r,
            buttonMinSize: const Size(0, 0),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            textStyle: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 14.sp,
              fontWeight: FontWeightHelper.bold,
              color: AppColors.mainDarkBlueColor,
            ),
          ),
      ],
    );
  }

  Widget _buildAcceptDeclineRow(BuildContext context) {
    return Row(
      children: [
        AppTextButton(
          text: 'orders.accept_order'.tr(),
          onPressed: () =>
              context.read<OrdersCubit>().acceptVendorOrder(orderId),
          borderRadius: 8.r,
          buttonMinSize: const Size(0, 0),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          textStyle: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 14.sp,
            fontWeight: FontWeightHelper.bold,
            color: Colors.white,
          ),
        ),
        Gap(12.w),
        AppTextButton(
          text: 'orders.decline_order'.tr(),
          onPressed: () => _confirmDecline(context),
          backgroundColor: const Color(0xFFEFEFEF),
          borderRadius: 8.r,
          buttonMinSize: const Size(0, 0),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          textStyle: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 14.sp,
            fontWeight: FontWeightHelper.bold,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
      ],
    );
  }

  void _confirmDecline(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          'orders.decline_order'.tr(),
          style: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 18.sp,
            fontWeight: FontWeightHelper.bold,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
        content: Text(
          'orders.decline_order_confirm'.tr(),
          style: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 15.sp,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('common.cancel'.tr()),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              cubit.declineVendorOrder(orderId);
            },
            child: Text(
              'orders.decline_order'.tr(),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showUpdateStatusDialog(
    BuildContext context,
    List<OrderStatus> availableStatuses,
  ) {
    if (availableStatuses.isEmpty) return;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          'Update Order Status',
          style: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 18.sp,
            fontWeight: FontWeightHelper.bold,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: availableStatuses
              .map(
                (status) => ListTile(
                  title: Text(
                    _statusLabel(status),
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 15.sp,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                  onTap: () async {
                    Navigator.of(dialogContext).pop();
                    await _requestStatusUpdate(context, status);
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Future<void> _requestStatusUpdate(
    BuildContext context,
    OrderStatus status,
  ) async {
    if (isVendorOrder && status == OrderStatus.outForDelivery) {
      // Let the status-selection route finish closing before opening the
      // confirmation route on top of the order detail page.
      await Future<void>.delayed(Duration.zero);
      if (!context.mounted) return;
      final confirmed = await showReadyForDeliveryConfirmation(context);
      if (!confirmed || !context.mounted) return;
    }

    if (isVendorOrder) {
      await context.read<OrdersCubit>().updateVendorOrderStatus(
        orderId,
        status,
      );
    } else {
      await context.read<OrdersCubit>().updateOrderStatus(orderId, status);
    }
  }

  String _statusLabel(OrderStatus status) => switch (status) {
    OrderStatus.pending => 'Pending',
    OrderStatus.preparing => 'Preparing',
    OrderStatus.cancellationRequested => 'Cancellation Requested',
    OrderStatus.outForDelivery => 'Out for Delivery',
    OrderStatus.delivered => 'Delivered',
    OrderStatus.cancelled => 'Cancelled',
  };
}
