import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';
import 'package:labees/core/widgets/product_price_text.dart';

class BrandProduct extends StatelessWidget {
  const BrandProduct({super.key, required this.product});
  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.router.push(ProductRoute(product: product));
      },
      child: SizedBox(
        height: 400.h,
        width: 225.w,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRect(
              child: CatalogAssetImage(
                imageUrl:
                    product.imagePaths.isEmpty ? null : product.imagePaths.first,
                fallbackAsset: CatalogAssets.productImages(
                  product.name,
                  brandName: product.brand.name,
                ).first,
                fit: BoxFit.cover,
                width: 225.w,
                height: 305.h,
              ),
            ),
            Gap(8.h),
            // Expanded so the price/name/brand block takes the remaining space
            // in the fixed-height card instead of being clipped ("half hidden").
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // Snoonu order: price (big) → product name → brand.
                  ProductPriceText(
                    product: product,
                    currentStyle: TextStyles.cairo18BlackBold,
                    oldStyle: TextStyles.cairo14greyBlueRegular,
                  ),
                  Gap(2.h),
                  Text(
                    product.name,
                    style: TextStyles.cairo16BlackMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Gap(2.h),
                  Text(
                    product.brand.name ?? '',
                    style: TextStyles.cairo14greyBlueRegular,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
