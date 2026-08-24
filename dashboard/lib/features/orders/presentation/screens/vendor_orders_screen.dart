import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_dropdown_field.dart';
import 'package:labees_dashboard/core/widgets/app_table.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/orders/data/models/vendor_order_list_item_model.dart';
import 'package:labees_dashboard/features/orders/presentation/cubits/orders_cubit.dart';
import 'package:labees_dashboard/features/orders/presentation/cubits/orders_state.dart';
import 'package:labees_dashboard/features/orders/presentation/screens/order_details_screen.dart';

class VendorOrdersScreen extends StatefulWidget {
  const VendorOrdersScreen({super.key});

  static const String routePath = '/vendor/orders';

  @override
  State<VendorOrdersScreen> createState() => _VendorOrdersScreenState();
}

class _VendorOrdersScreenState extends State<VendorOrdersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _activeStatus;
  String? _activeSort;

  static const List<({String value, String label})> _statusOptions = [
    (value: 'pending', label: 'Pending'),
    (value: 'preparing', label: 'Preparing'),
    (value: 'out_for_delivery', label: 'Out for Delivery'),
    (value: 'delivered', label: 'Delivered'),
    (value: 'cancelled', label: 'Cancelled'),
  ];

  static const List<({String value, String label})> _sortOptions = [
    (value: 'createdAt_desc', label: 'Newest First'),
    (value: 'createdAt_asc', label: 'Oldest First'),
    (value: 'total_desc', label: 'Highest Amount'),
    (value: 'total_asc', label: 'Lowest Amount'),
  ];

  @override
  void initState() {
    super.initState();
    context.read<OrdersCubit>().loadVendorOrders();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    context.read<OrdersCubit>().loadVendorOrders(
      status: _activeStatus,
      search: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
      sort: _activeSort,
    );
  }

  List<AppTableColumn<VendorOrderListItem>> get _columns => [
    AppTableColumn(
      label: 'ORDER #',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 3,
      cellBuilder: (order) => Text(
        order.trackingId,
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 13.sp,
          fontWeight: FontWeightHelper.bold,
          color: AppColors.mainDarkBlueColor,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    ),
    AppTableColumn(
      label: 'CUSTOMER',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 3,
      cellBuilder: (order) => Text(
        order.customer.fullName,
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 13.sp,
          fontWeight: FontWeightHelper.bold,
          color: AppColors.mainDarkBlueColor,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    ),
    AppTableColumn(
      label: 'DATE',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 2,
      cellBuilder: (order) => Text(
        _formatDate(order.createdAt),
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 11.sp,
          fontWeight: FontWeightHelper.bold,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
    ),
    AppTableColumn(
      label: 'PRODUCT(S)',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 3,
      cellBuilder: (order) => Text(
        order.previewItem?.product.name ?? '—',
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 13.sp,
          fontWeight: FontWeightHelper.bold,
          color: AppColors.mainDarkBlueColor,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    ),
    AppTableColumn(
      label: 'AMOUNT',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 2,
      cellBuilder: (order) => Text(
        'QAR ${order.total.toStringAsFixed(0)}',
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 13.sp,
          fontWeight: FontWeightHelper.bold,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
    ),
    AppTableColumn(
      label: 'STATUS',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 2,
      cellBuilder: (order) => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
          decoration: BoxDecoration(
            color: _statusBgColor(order.status),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Text(
            _statusLabel(order.status),
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 11.sp,
              fontWeight: FontWeightHelper.medium,
              color: _statusTextColor(order.status),
            ),
          ),
        ),
      ),
    ),
    // AppTableColumn(
    //   label: 'ACTIONS',
    //   headerStyle: TextStyles.cairo14DarkBlueBold,
    //   flex: 3,
    //   cellBuilder: (order) {
    //     final next = switch (order.status) {
    //       OrderStatus.pending => OrderStatus.preparing,
    //       OrderStatus.preparing => OrderStatus.outForDelivery,
    //       _ => null,
    //     };
    //     if (next == null) return const SizedBox.shrink();
    //     return AppTextButton(
    //       text: next == OrderStatus.preparing
    //           ? 'vendor_orders.mark_preparing'.tr()
    //           : 'vendor_orders.mark_out_for_delivery'.tr(),
    //       onPressed: () => context.read<OrdersCubit>().updateVendorOrderStatus(
    //         order.id,
    //         next,
    //       ),
    //       textStyle: TextStyles.cairo14DarkBlueBold,
    //       backgroundColor: next == OrderStatus.preparing
    //           ? AppColors.processingBadgeBg
    //           : AppColors.shippedBadgeBg,
    //       borderRadius: 6.r,
    //       padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
    //       buttonMinSize: Size(0, 36.h),
    //     );
    //   },
    // ),
  ];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    return BlocListener<OrdersCubit, OrdersState>(
      listenWhen: (_, curr) =>
          curr is VendorOrderStatusSuccess || curr is VendorOrderStatusError,
      listener: (context, state) {
        state.whenOrNull(
          vendorOrderStatusSuccess: () => AppNotifications.showSuccess(
            context,
            'vendor_orders.status_success'.tr(),
          ),
          vendorOrderStatusError: (message) =>
              AppNotifications.showError(context, message),
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 30.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Orders',
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 32.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
              Gap(4.h),
              Text(
                'Manage and track customer orders',
                style: TextStyles.cairo14greyBlueRegular,
              ),
              Gap(20.h),
              AppTextFormField(
                hintText: 'Search by tracking ID or customer',
                controller: _searchController,
                preffixWidget: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  child: Icon(
                    Icons.search,
                    size: 20.sp,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                validator: (_) => null,
                hintStyle: TextStyles.cairo16BlackRegular,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.offWhiteColor,
                    width: 1.3,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.offWhiteColor,
                    width: 1.3,
                  ),
                ),
                fillColor: AppColors.offWhiteColor,
                contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                onTextChangingStops: (_) => _applyFilters(),
              ),
              Gap(12.h),
              Row(
                children: [
                  AppDropdownField<String>(
                    hintText: 'Status',
                    isClearable: true,
                    value: _activeStatus,
                    items: _statusOptions
                        .map(
                          (o) => DropdownMenuItem(
                            value: o.value,
                            child: Text(o.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() => _activeStatus = value);
                      _applyFilters();
                    },
                  ),
                  Gap(12.w),
                  AppDropdownField<String>(
                    hintText: 'Sort',
                    isClearable: true,
                    value: _activeSort,
                    items: _sortOptions
                        .map(
                          (o) => DropdownMenuItem(
                            value: o.value,
                            child: Text(o.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() => _activeSort = value);
                      _applyFilters();
                    },
                  ),
                ],
              ),
              Gap(12.h),
              Expanded(
                child: ListenableBuilder(
                  listenable: cubit.vendorOrdersPagingController,
                  builder: (context, _) {
                    final controller = cubit.vendorOrdersPagingController;
                    final isLoading =
                        controller.itemList == null && controller.error == null;
                    return AppTable<VendorOrderListItem>(
                      columns: _columns,
                      items: controller.itemList ?? [],
                      isLoading: isLoading,
                      onRowTap: (order) => context.push(
                        OrderDetailsScreen.routePath,
                        extra: order.id,
                      ),
                      rowDividerColor: AppColors.greyColor.withValues(
                        alpha: 0.2,
                      ),
                      emptyWidget: controller.error != null
                          ? ErrorRetryWidget(
                              message: controller.error?.toString(),
                              onRetry: () =>
                                  context.read<OrdersCubit>().loadVendorOrders(
                                    status: _activeStatus,
                                    search:
                                        _searchController.text.trim().isEmpty
                                        ? null
                                        : _searchController.text.trim(),
                                    sort: _activeSort,
                                  ),
                            )
                          : Text(
                              'vendor_orders.empty'.tr(),
                              style: TextStyles.cairo14greyBlueRegular,
                            ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Color _statusBgColor(OrderStatus status) => switch (status) {
    OrderStatus.pending => AppColors.pendingBadgeBg,
    OrderStatus.preparing => AppColors.processingBadgeBg,
    OrderStatus.cancellationRequested => AppColors.pendingBadgeBg,
    OrderStatus.outForDelivery => AppColors.shippedBadgeBg,
    OrderStatus.delivered => AppColors.approvedBadgeBg,
    OrderStatus.cancelled => AppColors.rejectedBadgeBg,
  };

  Color _statusTextColor(OrderStatus status) => switch (status) {
    OrderStatus.pending => AppColors.pendingBadgeText,
    OrderStatus.preparing => AppColors.mainDarkBlueColor,
    OrderStatus.cancellationRequested => AppColors.pendingBadgeText,
    OrderStatus.outForDelivery => AppColors.shippedBadgeText,
    OrderStatus.delivered => AppColors.approvedBadgeText,
    OrderStatus.cancelled => AppColors.rejectedBadgeText,
  };

  String _statusLabel(OrderStatus status) => switch (status) {
    OrderStatus.pending => 'Pending',
    OrderStatus.preparing => 'Preparing',
    OrderStatus.cancellationRequested => 'Cancel Req.',
    OrderStatus.outForDelivery => 'Out for Delivery',
    OrderStatus.delivered => 'Delivered',
    OrderStatus.cancelled => 'Cancelled',
  };
}
