import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/routing/app_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_stat_card.dart';
import 'package:labees_dashboard/core/widgets/app_table.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/orders/data/models/order_list_item_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_stats_model.dart';
import 'package:labees_dashboard/features/orders/presentation/cubits/orders_cubit.dart';
import 'package:labees_dashboard/features/orders/presentation/cubits/orders_state.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/features/orders/presentation/widgets/orders_filter_chip.dart';

/// Admin – Orders Management screen.
///
/// Displays stat cards, a searchable orders table with live data from [OrdersCubit].
class AdminOrdersManagementScreen extends StatefulWidget {
  const AdminOrdersManagementScreen({super.key});

  static const String routePath = '/admin/orders';

  @override
  State<AdminOrdersManagementScreen> createState() =>
      _AdminOrdersManagementScreenState();
}

class _AdminOrdersManagementScreenState
    extends State<AdminOrdersManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _activeStatus;

  static const List<({String value, String label})> _statusOptions = [
    (value: 'pending', label: 'Pending'),
    (value: 'preparing', label: 'Preparing'),
    (value: 'out_for_delivery', label: 'Out for Delivery'),
    (value: 'delivered', label: 'Delivered'),
    (value: 'cancelled', label: 'Cancelled'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cubit = context.read<OrdersCubit>();
      cubit.fetchOrderStats();
      cubit.fetchOrders();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    context.read<OrdersCubit>().fetchOrders(
      status: _activeStatus,
      search: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
    );
  }

  void _onOrderTap(OrderListItemModel order) {
    context.push(adminOrderDetailsPath, extra: order.id);
  }

  // ── Column definitions ────────────────────────────────────────────────────
  List<AppTableColumn<OrderListItemModel>> get _columns => [
    AppTableColumn<OrderListItemModel>(
      label: 'ORDER #',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 2,
      cellBuilder: (item) => Text(
        item.trackingId,
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 13.sp,
          fontWeight: FontWeightHelper.bold,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
    ),
    AppTableColumn<OrderListItemModel>(
      label: 'CUSTOMER',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 3,
      cellBuilder: (item) => Text(
        item.customer.fullName,
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 13.sp,
          fontWeight: FontWeightHelper.bold,
          color: AppColors.mainDarkBlueColor,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    ),
    AppTableColumn<OrderListItemModel>(
      label: 'DATE',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 2,
      cellBuilder: (item) => Text(
        _formatDate(item.createdAt),
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 11.sp,
          fontWeight: FontWeightHelper.bold,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
    ),
    AppTableColumn<OrderListItemModel>(
      label: 'STATUS',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 2,
      cellBuilder: (item) => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          decoration: BoxDecoration(
            color: _statusBgColor(item.status),
            borderRadius: BorderRadius.circular(11.r),
          ),
          child: Text(
            _statusLabel(item.status),
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 11.sp,
              fontWeight: FontWeightHelper.bold,
              color: _statusTextColor(item.status),
            ),
          ),
        ),
      ),
    ),
    AppTableColumn<OrderListItemModel>(
      label: 'TOTAL',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 2,
      cellBuilder: (item) => Text(
        'QAR ${item.total.toStringAsFixed(2)}',
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 13.sp,
          fontWeight: FontWeightHelper.bold,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTopBar(),
            SizedBox(height: 52.h),
            _buildStatCardsSection(),
            SizedBox(height: 52.h),
            _buildOrdersTableCard(),
          ],
        ),
      ),
    );
  }

  // ── Top bar ──────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Text(
      'Orders Management',
      style: TextStyle(
        fontFamily: FontFamilyHelper.changa,
        fontSize: 30.sp,
        fontWeight: FontWeightHelper.bold,
        color: AppColors.mainDarkBlueColor,
      ),
    );
  }

  // ── Stat cards ───────────────────────────────────────────────────────────
  Widget _buildStatCardsSection() {
    return BlocBuilder<OrdersCubit, OrdersState>(
      buildWhen: (_, curr) => curr.maybeWhen(
        statsLoading: () => true,
        statsSuccess: (_) => true,
        statsError: (_) => true,
        orElse: () => false,
      ),
      builder: (context, state) => state.maybeWhen(
        statsLoading: () => _buildStatCards(null),
        statsSuccess: (stats) => _buildStatCards(stats),
        statsError: (message) => SizedBox(
          height: 120.h,
          child: ErrorRetryWidget(
            message: message,
            onRetry: () => context.read<OrdersCubit>().fetchOrderStats(),
          ),
        ),
        orElse: () => _buildStatCards(null),
      ),
    );
  }

  Widget _buildStatCards(OrderStatsModel? stats) {
    return Row(
      spacing: 16.w,
      children: [
        AppStatCard(
          iconBgColor: AppColors.mainDarkBlueColor,
          borderRadius: 20.r,
          iconWidget: const Icon(
            Icons.shopping_cart_outlined,
            color: Colors.white,
            size: 28,
          ),
          title: 'Total Orders',
          value: stats != null ? _formatCount(stats.totalOrders) : '—',
        ),
        AppStatCard(
          iconBgColor: AppColors.pendingBadgeBg,
          borderRadius: 20.r,
          iconWidget: const Icon(
            Icons.hourglass_bottom_outlined,
            color: AppColors.pendingBadgeText,
            size: 28,
          ),
          title: 'Pending Orders',
          value: stats != null ? _formatCount(stats.pendingCount) : '—',
        ),
        AppStatCard(
          iconBgColor: AppColors.approvedBadgeBg,
          borderRadius: 20.r,
          iconWidget: const Icon(
            Icons.check_circle_outline,
            color: Color(0xFF115915),
            size: 28,
          ),
          // FR-031: renamed from "Completed Orders" → "Delivered Orders" to match API field
          title: 'Delivered Orders',
          value: stats != null ? _formatCount(stats.deliveredCount) : '—',
        ),
      ],
    );
  }

  // ── Orders table card ─────────────────────────────────────────────────────
  Widget _buildOrdersTableCard() {
    final cubit = context.read<OrdersCubit>();
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        children: [
          Gap(24.h),
          _buildSearchRow(),
          Gap(12.h),
          _buildFiltersRow(),
          Gap(24.h),
          ListenableBuilder(
            listenable: cubit.pagingController,
            builder: (context, _) {
              final controller = cubit.pagingController;
              final isFirstPageLoading =
                  controller.itemList == null && controller.error == null;

              return AppTable<OrderListItemModel>(
                columns: _columns,
                items: controller.itemList ?? [],
                shrinkWrap: true,
                showOuterBorder: false,
                isLoading: isFirstPageLoading,
                onRowTap: _onOrderTap,
                rowDividerColor: AppColors.greyColor.withValues(alpha: 0.2),
                emptyWidget: controller.error != null
                    ? ErrorRetryWidget(
                        message: controller.error?.toString(),
                        onRetry: _applyFilters,
                      )
                    : Text(
                        'No orders found',
                        style: TextStyles.cairo14greyBlueRegular,
                      ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ── Search row ───────────────────────────────────────────────────────────
  Widget _buildSearchRow() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Container(
            width: 400.w,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.mainDarkBlueColor),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: AppTextFormField(
              hintText: 'Search Orders By Order #, Customer....',
              controller: _searchController,
              validator: (_) => null,
              inputStyle: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 13.sp,
                color: AppColors.mainDarkBlueColor,
              ),
              hintStyle: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 12.sp,
                color: AppColors.greyBlueColor,
              ),
              preffixIcon: Icons.search,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                vertical: 10.h,
                horizontal: 2.w,
              ),
              onTextChangingStops: (_) => _applyFilters(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Filters row ──────────────────────────────────────────────────────────
  Widget _buildFiltersRow() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          OrdersFilterChip(
            hintText: 'Status',
            value: _activeStatus,
            items: _statusOptions
                .map((o) => DropdownMenuItem(value: o.value, child: Text(o.label)))
                .toList(),
            onChanged: (value) {
              setState(() => _activeStatus = value);
              _applyFilters();
            },
          ),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(count % 1000 == 0 ? 0 : 1)}k';
    }
    return count.toString();
  }

  Color _statusBgColor(OrderStatus status) => switch (status) {
    OrderStatus.pending => AppColors.pendingBadgeBg,
    OrderStatus.preparing => AppColors.processingBadgeBg,
    OrderStatus.cancellationRequested => AppColors.pendingBadgeBg,
    OrderStatus.outForDelivery => AppColors.processingBadgeBg,
    OrderStatus.delivered => AppColors.approvedBadgeBg,
    OrderStatus.cancelled => AppColors.rejectedBadgeBg,
  };

  Color _statusTextColor(OrderStatus status) => switch (status) {
    OrderStatus.pending => AppColors.pendingBadgeText,
    OrderStatus.preparing => AppColors.mainDarkBlueColor,
    OrderStatus.cancellationRequested => AppColors.pendingBadgeText,
    OrderStatus.outForDelivery => AppColors.mainDarkBlueColor,
    OrderStatus.delivered => const Color(0xFF115915),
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
