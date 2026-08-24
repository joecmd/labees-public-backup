import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/orders/data/models/order_brand_model.dart';
import 'package:labees/features/orders/data/models/order_item_model.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';

class OrderProductItem extends StatelessWidget {
  const OrderProductItem({super.key, required this.item, required this.brand});

  final OrderItemModel item;
  final OrderBrandModel? brand;

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    final imagePath = product?.imagePath ?? '';
    final brandName = brand?.name ?? 'Unknown Brand';
    final productName = product?.name ?? 'Unknown Product';
    final price = item.priceAtPurchase ?? 0;

    return Row(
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
        Gap(16.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                productName,
                style: TextStyles.cairo18BlackBold,
                overflow: TextOverflow.ellipsis,
              ),
              Text(brandName, style: TextStyles.cairo16GreyBlueRegular),
              Text(
                'QAR ${price.toStringAsFixed(2)}',
                style: TextStyles.cairo16GreyBlueRegular,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
