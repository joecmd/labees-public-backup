import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/features/orders/data/models/order_preview_model.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';

class OrderCardWidget extends StatelessWidget {
  const OrderCardWidget({
    super.key,
    required this.order,
    required this.onMoreDetails,
    this.onTrackOrder,
  });

  final OrderPreviewModel order;
  final VoidCallback onMoreDetails;
  final VoidCallback? onTrackOrder;

  @override
  Widget build(BuildContext context) {
    final brandName =
        order.brand?.name ?? context.tr(LocaleKeys.common_unknownBrand);
    final product = order.previewItem?.product;
    final variantDetails = order.previewItem?.variantDetails;
    final imagePath = product?.imagePath ?? '';
    final productName =
        product?.name ?? context.tr(LocaleKeys.common_unknownProduct);
    final price = order.previewItem?.priceAtPurchase ?? 0;
    final size = variantDetails?.size ?? '';
    final color = variantDetails?.color ?? '';
    final quantity = order.previewItem?.quantity ?? 0;
    final status = order.status ?? OrderStatus.pending;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(brandName, style: TextStyles.cairo18BlackBold),
        Gap(16.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 80.w,
              height: 80.w,
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: AppColors.offWhiteColor,
              ),
              child: CatalogAssetImage(
                imageUrl: imagePath,
                fallbackAsset: CatalogAssets.productImages(
                  productName,
                  brandName: brandName,
                ).first,
                fit: BoxFit.cover,
              ),
            ),
            Gap(12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    productName,
                    style: TextStyles.cairo16BlackBold,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${context.tr(LocaleKeys.product_qat)} ${price.toStringAsFixed(2)}',
                    style: TextStyles.cairo15GreyRegular,
                  ),
                  Text(
                    '${context.tr(LocaleKeys.product_size)}: $size${color.isNotEmpty ? ', ${context.tr(LocaleKeys.product_color)}: $color' : ''}, ${context.tr(LocaleKeys.common_qty)} $quantity',
                    style: TextStyles.cairo15GreyRegular,
                  ),
                ],
              ),
            ),
          ],
        ),
        Gap(16.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.tr(LocaleKeys.orders_deliveryStatus),
              style: TextStyles.cairo16BlackBold,
            ),
            Text(
              context.tr(status.labelKey),
              style: TextStyles.cairo16BlackBold,
            ),
          ],
        ),
        Gap(16.h),
        Row(
          children: [
            Expanded(
              child: AppTextButton(
                onPressed: onMoreDetails,
                text: context.tr(LocaleKeys.common_moreDetails),
                padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
                buttonMinSize: Size(0, 0),
                textStyle: TextStyles.cairo14WhiteBold,
                borderRadius: 200,
              ),
            ),
            Gap(10.w),
            Expanded(
              child: AppTextButton(
                onPressed: onTrackOrder,
                text: context.tr(LocaleKeys.orders_trackMyOrder),
                padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
                buttonMinSize: Size(0, 0),
                textStyle: TextStyles.cairo14WhiteBold,
                borderRadius: 200,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
