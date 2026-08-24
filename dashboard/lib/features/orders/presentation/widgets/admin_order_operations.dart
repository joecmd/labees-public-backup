import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/features/orders/data/models/order_customer_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_detail_model.dart';
import 'package:labees_dashboard/features/orders/data/models/vendor_order_detail_model.dart';
import 'package:labees_dashboard/core/network/models/order_brand_model.dart';
import 'package:labees_dashboard/features/orders/presentation/cubits/orders_cubit.dart';
import 'package:labees_dashboard/features/orders/presentation/cubits/orders_state.dart';
import 'package:labees_dashboard/features/orders/presentation/services/order_invoice_service.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminOrderHeaderActions extends StatelessWidget {
  final OrderDetailModel order;

  const AdminOrderHeaderActions({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final phone = order.customer.phone?.trim();
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        _ActionButton(
          tooltip: 'orders.download_invoice'.tr(),
          icon: Icons.download_outlined,
          onPressed: () => _downloadInvoice(context),
        ),
        _ActionButton(
          tooltip: 'orders.call_customer'.tr(),
          icon: Icons.phone_outlined,
          onPressed: phone == null || phone.isEmpty
              ? null
              : () => _launch(context, Uri(scheme: 'tel', path: phone)),
        ),
        _ActionButton(
          tooltip: 'orders.email_customer'.tr(),
          icon: Icons.email_outlined,
          onPressed: order.customer.email.trim().isEmpty
              ? null
              : () => _launch(
                  context,
                  Uri(
                    scheme: 'mailto',
                    path: order.customer.email.trim(),
                    queryParameters: {
                      'subject': 'Labees order ${order.trackingId}',
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _downloadInvoice(BuildContext context) async {
    try {
      await OrderInvoiceService.download(order);
      if (context.mounted) {
        AppNotifications.showSuccess(context, 'orders.invoice_downloaded'.tr());
      }
    } catch (_) {
      if (context.mounted) {
        AppNotifications.showError(context, 'orders.invoice_error'.tr());
      }
    }
  }

  Future<void> _launch(BuildContext context, Uri uri) async {
    try {
      final launched = await launchUrl(uri);
      if (launched || !context.mounted) return;
      AppNotifications.showError(context, 'orders.contact_error'.tr());
    } catch (_) {
      if (context.mounted) {
        AppNotifications.showError(context, 'orders.contact_error'.tr());
      }
    }
  }
}

/// Builds the vendor order header actions (currently the invoice download).
/// The vendor order model is field-compatible with [OrderDetailModel] for
/// everything the invoice reads, so we adapt it rather than duplicate the PDF
/// layout. Vendors do not get customer call/email actions here.
class VendorOrderHeaderActions extends StatelessWidget {
  final VendorOrderDetailModel order;

  const VendorOrderHeaderActions({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        _ActionButton(
          tooltip: 'orders.download_invoice'.tr(),
          icon: Icons.download_outlined,
          onPressed: () => _downloadInvoice(context),
        ),
      ],
    );
  }

  Future<void> _downloadInvoice(BuildContext context) async {
    try {
      await OrderInvoiceService.download(order.toOrderDetail());
      if (context.mounted) {
        AppNotifications.showSuccess(context, 'orders.invoice_downloaded'.tr());
      }
    } catch (_) {
      if (context.mounted) {
        AppNotifications.showError(context, 'orders.invoice_error'.tr());
      }
    }
  }
}

/// Adapts a [VendorOrderDetailModel] to the [OrderDetailModel] the invoice
/// service consumes. All shared fields copy across 1:1; the vendor model lacks
/// admin-only fields, which the invoice does not read.
extension VendorOrderDetailInvoiceAdapter on VendorOrderDetailModel {
  OrderDetailModel toOrderDetail() {
    return OrderDetailModel(
      id: id,
      trackingId: trackingId,
      status: status,
      subtotal: subtotal,
      shippingCost: shippingCost,
      freeShippingCouponCode: freeShippingCouponCode,
      total: total,
      estimatedDeliveryDate: null,
      adminNotes: const [],
      brand: brand ?? const OrderBrandModel(id: '', name: ''),
      customer: OrderCustomerModel(
        id: customer.id,
        fullName: customer.fullName,
        email: customer.email,
        phone: customer.phone,
      ),
      shippingAddress: shippingAddress,
      items: items,
      timeline: timeline,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  const _ActionButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: IconButton.outlined(
        onPressed: onPressed,
        icon: Icon(icon, size: 20.sp),
        color: AppColors.mainDarkBlueColor,
        disabledColor: AppColors.greyColor.withValues(alpha: 0.45),
        style: IconButton.styleFrom(
          minimumSize: Size(42.w, 42.h),
          side: BorderSide(
            color: onPressed == null
                ? AppColors.offWhiteColor
                : AppColors.greyBlueColor.withValues(alpha: 0.35),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
      ),
    );
  }
}

class AdminOrderNotes extends StatelessWidget {
  final String orderId;
  final List<OrderAdminNoteModel> notes;

  const AdminOrderNotes({
    super.key,
    required this.orderId,
    required this.notes,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'orders.internal_notes'.tr(),
          style: TextStyles.cairo20DarkBlueBold,
        ),
        Gap(2.h),
        Text(
          'orders.internal_notes_hint'.tr(),
          style: TextStyles.cairo14greyBlueRegular,
        ),
        Gap(16.h),
        if (notes.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Text(
              'orders.no_internal_notes'.tr(),
              style: TextStyles.cairo14greyBlueRegular,
            ),
          )
        else
          ...notes.map(
            (note) => Container(
              width: double.infinity,
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsetsDirectional.only(start: 14.w),
              decoration: BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(color: AppColors.tealColor, width: 3.w),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(note.text, style: TextStyles.cairo15DarkBlueRegular),
                  Gap(4.h),
                  Text(
                    '${note.adminName} - ${DateFormat('dd MMM yyyy, HH:mm').format(note.createdAt.toLocal())}',
                    style: TextStyles.cairo12greyBlueRegular,
                  ),
                ],
              ),
            ),
          ),
        Gap(8.h),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 720.w),
          child: AppTextFormField(
            controller: cubit.orderNoteController,
            hintText: 'orders.note_placeholder'.tr(),
            maxLines: 3,
            textInputAction: TextInputAction.newline,
            validator: (_) => null,
          ),
        ),
        Gap(12.h),
        BlocBuilder<OrdersCubit, OrdersState>(
          buildWhen: (_, current) => current.maybeWhen(
            noteLoading: () => true,
            noteSuccess: () => true,
            noteError: (_) => true,
            orElse: () => false,
          ),
          builder: (context, state) {
            final isLoading = state.maybeWhen(
              noteLoading: () => true,
              orElse: () => false,
            );
            return AppTextButton(
              text: 'orders.add_note'.tr(),
              prefixIcon: Icon(
                Icons.add_comment_outlined,
                size: 18.sp,
                color: Colors.white,
              ),
              isLoading: isLoading,
              onPressed: isLoading ? null : () => _addNote(context, cubit),
              buttonMinSize: Size(0, 42.h),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              textStyle: TextStyles.cairo14WhiteBold,
            );
          },
        ),
      ],
    );
  }

  void _addNote(BuildContext context, OrdersCubit cubit) {
    final text = cubit.orderNoteController.text.trim();
    if (text.isEmpty) {
      AppNotifications.showError(context, 'orders.note_required'.tr());
      return;
    }
    cubit.addOrderNote(orderId, text);
  }
}
