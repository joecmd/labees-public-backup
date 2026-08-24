import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:intl/intl.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/routing/app_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/users/data/models/customer_order_summary_model.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_cubit.dart';

/// Order history table driven by [PagingController] for Customer Details screen.
class CustomerOrderHistoryTable extends StatefulWidget {
  final PagingController<int, CustomerOrderSummaryModel> pagingController;

  const CustomerOrderHistoryTable({super.key, required this.pagingController});

  @override
  State<CustomerOrderHistoryTable> createState() =>
      _CustomerOrderHistoryTableState();
}

class _CustomerOrderHistoryTableState extends State<CustomerOrderHistoryTable> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.offWhiteColor),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.mainDarkBlueColor.withValues(alpha: 0.2),
            blurRadius: 20.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
            child: Row(
              children: [
                Text(
                  'Order History',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 18.sp,
                    fontWeight: FontWeightHelper.bold,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 240.w,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.mainDarkBlueColor),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: AppTextFormField(
                    hintText: 'Search orders...',
                    controller: _searchController,
                    validator: (_) => null,
                    inputStyle: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 12.sp,
                      color: AppColors.mainDarkBlueColor,
                    ),
                    hintStyle: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 11.sp,
                      color: AppColors.greyBlueColor,
                    ),
                    preffixIcon: Icons.search,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 8.h,
                      horizontal: 2.w,
                    ),
                    onTextChangingStops: (q) =>
                        context.read<UsersCubit>().searchCustomerOrders(q),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.offWhiteColor),
          _buildColumnLabels(),
          Divider(height: 1, color: AppColors.offWhiteColor),
          PagedListView<int, CustomerOrderSummaryModel>(
            pagingController: widget.pagingController,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            builderDelegate:
                PagedChildBuilderDelegate<CustomerOrderSummaryModel>(
                  noItemsFoundIndicatorBuilder: (_) => Padding(
                    padding: EdgeInsets.all(24.r),
                    child: Center(
                      child: Text(
                        'No orders found',
                        style: TextStyle(
                          fontFamily: FontFamilyHelper.cairo,
                          fontSize: 14.sp,
                          color: AppColors.greyBlueColor,
                        ),
                      ),
                    ),
                  ),
                  firstPageErrorIndicatorBuilder: (ctx) => Padding(
                    padding: EdgeInsets.all(16.r),
                    child: ErrorRetryWidget(
                      onRetry: () =>
                          widget.pagingController.retryLastFailedRequest(),
                    ),
                  ),
                  newPageErrorIndicatorBuilder: (ctx) => Center(
                    child: TextButton(
                      onPressed: () =>
                          widget.pagingController.retryLastFailedRequest(),
                      child: Text(
                        'Retry',
                        style: TextStyle(
                          fontFamily: FontFamilyHelper.cairo,
                          fontSize: 13.sp,
                          color: AppColors.mainDarkBlueColor,
                        ),
                      ),
                    ),
                  ),
                  itemBuilder: (_, order, index) => _OrderRow(
                    order: order,
                    isLast:
                        index ==
                        (widget.pagingController.itemList?.length ?? 0) - 1,
                  ),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildColumnLabels() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Row(
        children: [
          _label('Tracking ID', flex: 3),
          _label('Brand', flex: 3),
          _label('Status', flex: 2),
          _label('Items', flex: 1),
          _label('Total', flex: 2),
          _label('Date', flex: 3),
        ],
      ),
    );
  }

  Widget _label(String text, {required int flex}) => Expanded(
    flex: flex,
    child: Text(
      text.toUpperCase(),
      style: TextStyle(
        fontFamily: FontFamilyHelper.cairo,
        fontSize: 12.sp,
        fontWeight: FontWeightHelper.bold,
        color: AppColors.mainDarkBlueColor,
      ),
    ),
  );
}

class _OrderRow extends StatelessWidget {
  final CustomerOrderSummaryModel order;
  final bool isLast;

  const _OrderRow({required this.order, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor) = _statusColors(order.status);

    return Column(
      children: [
        InkWell(
          onTap: () => context.push(adminOrderDetailsPath, extra: order.id),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    order.trackingId,
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 12.sp,
                      fontWeight: FontWeightHelper.medium,
                      color: AppColors.mainDarkBlueColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    order.brand.name,
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 13.sp,
                      fontWeight: FontWeightHelper.medium,
                      color: AppColors.mainDarkBlueColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(11.r),
                      ),
                      child: Text(
                        _statusLabel(order.status),
                        style: TextStyle(
                          fontFamily: FontFamilyHelper.cairo,
                          fontSize: 10.sp,
                          fontWeight: FontWeightHelper.bold,
                          color: textColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    '${order.itemCount}',
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 13.sp,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '${order.total.toStringAsFixed(2)} QAR',
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 12.sp,
                      fontWeight: FontWeightHelper.medium,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    DateFormat('MMM d, y').format(order.createdAt),
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 12.sp,
                      color: AppColors.greyBlueColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            color: AppColors.greyColor.withValues(alpha: 0.25),
          ),
      ],
    );
  }

  (Color, Color) _statusColors(OrderStatus status) {
    switch (status) {
      case OrderStatus.delivered:
        return (AppColors.approvedBadgeBg, const Color(0xFF115915));
      case OrderStatus.cancelled:
      case OrderStatus.cancellationRequested:
        return (const Color(0xFFFEE2E2), const Color(0xFFBB3429));
      case OrderStatus.pending:
        return (const Color(0xFFFEF9C3), const Color(0xFF963A00));
      case OrderStatus.outForDelivery:
      case OrderStatus.preparing:
        return (const Color(0xFFDBEAEF), const Color(0xFF5377ED));
    }
  }

  String _statusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.outForDelivery:
        return 'Out for Delivery';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
      case OrderStatus.cancellationRequested:
        return 'Cancel Requested';
    }
  }
}
