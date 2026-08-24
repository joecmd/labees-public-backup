import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_table.dart';

// Each order row's data used by the table and passed to callbacks.
typedef OrderRowData = ({
  String orderId,
  String date,
  String productName,
  String customerName,
  String amount,
  OrderStatus status,
});

const List<OrderRowData> kMockOrders = [
  (
    orderId: '#12345',
    date: '2023-08-15',
    productName: 'Handmade Soap',
    customerName: 'Sophia Clark',
    amount: 'QAR 25.00',
    status: OrderStatus.outForDelivery,
  ),
  (
    orderId: '#12346',
    date: '2023-08-16',
    productName: 'Organic Tea',
    customerName: 'Liam Carter',
    amount: 'QAR 15.00',
    status: OrderStatus.delivered,
  ),
  (
    orderId: '#12347',
    date: '2023-08-17',
    productName: 'Artisan Candle',
    customerName: 'Olivia Bennett',
    amount: 'QAR 30.00',
    status: OrderStatus.preparing,
  ),
  (
    orderId: '#12348',
    date: '2023-08-18',
    productName: 'Natural Lotion',
    customerName: 'Noah Foster',
    amount: 'QAR 20.00',
    status: OrderStatus.outForDelivery,
  ),
  (
    orderId: '#12349',
    date: '2023-08-19',
    productName: 'Handmade Soap',
    customerName: 'Ava Harper',
    amount: 'QAR 25.00',
    status: OrderStatus.delivered,
  ),
  (
    orderId: '#12350',
    date: '2023-08-20',
    productName: 'Organic Tea',
    customerName: 'Ethan Hayes',
    amount: 'QAR 15.00',
    status: OrderStatus.preparing,
  ),
  (
    orderId: '#12351',
    date: '2023-08-21',
    productName: 'Artisan Candle',
    customerName: 'Isabella Reed',
    amount: 'QAR 30.00',
    status: OrderStatus.outForDelivery,
  ),
  (
    orderId: '#12352',
    date: '2023-08-22',
    productName: 'Natural Lotion',
    customerName: 'Jackson Cole',
    amount: 'QAR 20.00',
    status: OrderStatus.delivered,
  ),
  (
    orderId: '#12353',
    date: '2023-08-23',
    productName: 'Handmade Soap',
    customerName: 'Mia Hughes',
    amount: 'QAR 25.00',
    status: OrderStatus.preparing,
  ),
  (
    orderId: '#12354',
    date: '2023-08-24',
    productName: 'Organic Tea',
    customerName: 'Aiden Brooks',
    amount: 'QAR 15.00',
    status: OrderStatus.outForDelivery,
  ),
];

class OrdersTable extends StatelessWidget {
  final void Function(OrderRowData order)? onViewTap;
  final void Function(OrderRowData order)? onRowTap;

  /// Drives the unified [AppTable] loading presentation (FR-002).
  final bool isLoading;

  const OrdersTable({
    super.key,
    this.onViewTap,
    this.onRowTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppTable<OrderRowData>(
      items: kMockOrders,
      isLoading: isLoading,
      columns: _buildColumns(),
      onRowTap: onRowTap,
      headerHeight: 67.h,
      horizontalPadding: 16.w,
    );
  }

  List<AppTableColumn<OrderRowData>> _buildColumns() {
    return [
      AppTableColumn(
        label: 'Order ID',
        fixedWidth: 112.w,
        cellBuilder: (o) =>
            Text(o.orderId, style: TextStyles.cairo14DarkBlueRegular),
      ),
      AppTableColumn(
        label: 'Date',
        fixedWidth: 104.w,
        cellBuilder: (o) =>
            Text(o.date, style: TextStyles.cairo14DarkBlueRegular),
      ),
      AppTableColumn(
        label: 'Product(s)',
        fixedWidth: 132.w,
        cellBuilder: (o) =>
            Text(o.productName, style: TextStyles.cairo14DarkBlueRegular),
      ),
      AppTableColumn(
        label: 'Customer Name',
        fixedWidth: 126.w,
        cellBuilder: (o) =>
            Text(o.customerName, style: TextStyles.cairo14DarkBlueRegular),
      ),
      AppTableColumn(
        label: 'Amount',
        fixedWidth: 114.w,
        cellBuilder: (o) =>
            Text(o.amount, style: TextStyles.cairo14DarkBlueRegular),
      ),
      AppTableColumn(
        label: 'Status',
        fixedWidth: 148.w,
        cellBuilder: (o) => _OrderStatusBadge(status: o.status),
      ),
      AppTableColumn(
        label: 'Actions',
        fixedWidth: 98.w,
        cellBuilder: (o) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          // onTap: () => onViewTap?.call(o),
          child: Text('View', style: TextStyles.cairo14DarkBlueBold),
        ),
      ),
    ];
  }
}

class _OrderStatusBadge extends StatelessWidget {
  final OrderStatus status;

  const _OrderStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, String label) = switch (status) {
      OrderStatus.outForDelivery => (
        AppColors.shippedBadgeBg,
        AppColors.shippedBadgeText,
        'Shipped',
      ),
      OrderStatus.delivered => (
        AppColors.approvedBadgeBg,
        AppColors.approvedBadgeText,
        'Delivered',
      ),
      _ => (
        AppColors.processingBadgeBg,
        AppColors.mainDarkBlueColor,
        'Processing',
      ),
    };

    return Padding(
      padding: EdgeInsets.only(right: 32.w),
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: fg,
          ),
        ),
      ),
    );
  }
}
