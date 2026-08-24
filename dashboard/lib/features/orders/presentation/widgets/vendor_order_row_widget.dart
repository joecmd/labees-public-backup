import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/helpers/extensions.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/features/orders/data/models/vendor_order_list_item_model.dart';

class VendorOrderRowWidget extends StatelessWidget {
  final VendorOrderListItem order;
  final VoidCallback? onTap;
  final VoidCallback? onAdvanceStatus;

  const VendorOrderRowWidget({
    super.key,
    required this.order,
    this.onTap,
    this.onAdvanceStatus,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.offWhiteColor, width: 1),
        ),
        child: Row(
          children: [
            // Tracking ID
            SizedBox(
              width: 140.w,
              child: Text(
                order.trackingId,
                style: TextStyles.cairo14DarkBlueBold,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 12.w),
            // Customer
            Expanded(
              flex: 2,
              child: Text(
                order.customer.fullName,
                style: TextStyles.cairo14DarkBlueRegular,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 12.w),
            // Product preview
            Expanded(
              flex: 2,
              child: Text(
                order.previewItem?.product.name ?? '—',
                style: TextStyles.cairo14DarkBlueRegular,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 12.w),
            // Amount
            SizedBox(
              width: 80.w,
              child: Text(
                formatQar(order.total),
                style: TextStyles.cairo14DarkBlueRegular,
              ),
            ),
            SizedBox(width: 12.w),
            // Status badge
            _VendorOrderStatusBadge(status: order.status),
            SizedBox(width: 12.w),
            // Advance-status button
            SizedBox(
              width: 160.w,
              child: switch (order.status) {
                OrderStatus.pending => AppTextButton(
                  text: 'vendor_orders.mark_preparing'.tr(),
                  onPressed: onAdvanceStatus,
                  textStyle: TextStyles.cairo14DarkBlueBold,
                  backgroundColor: AppColors.processingBadgeBg,
                  borderRadius: 6.r,
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 8.h,
                  ),
                  buttonMinSize: Size(0, 36.h),
                ),
                OrderStatus.preparing => AppTextButton(
                  text: 'vendor_orders.mark_out_for_delivery'.tr(),
                  onPressed: onAdvanceStatus,
                  textStyle: TextStyles.cairo14DarkBlueBold,
                  backgroundColor: AppColors.shippedBadgeBg,
                  borderRadius: 6.r,
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 8.h,
                  ),
                  buttonMinSize: Size(0, 36.h),
                ),
                _ => const SizedBox.shrink(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _VendorOrderStatusBadge extends StatelessWidget {
  final OrderStatus status;

  const _VendorOrderStatusBadge({required this.status});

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
      OrderStatus.cancelled || OrderStatus.cancellationRequested => (
        AppColors.rejectedBadgeBg,
        AppColors.rejectedBadgeText,
        'Cancelled',
      ),
      _ => (
        AppColors.processingBadgeBg,
        AppColors.mainDarkBlueColor,
        status.name,
      ),
    };

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 12.sp,
          fontWeight: FontWeight.w500,
          color: fg,
        ),
      ),
    );
  }
}
