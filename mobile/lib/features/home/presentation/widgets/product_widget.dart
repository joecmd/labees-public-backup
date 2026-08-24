import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/features/product/presentation/widgets/product_favorite_button.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';
import 'package:labees/core/widgets/product_price_text.dart';

class ProductWidget extends StatelessWidget {
  const ProductWidget({super.key, required this.product});
  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.router.push(ProductRoute(product: product));
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 0.76,
                child: Container(
                  width: double.infinity,
                  clipBehavior: Clip.hardEdge,
                  decoration: const BoxDecoration(),
                  child: CatalogAssetImage(
                    imageUrl: product.imagePaths.isEmpty
                        ? null
                        : product.imagePaths.first,
                    fallbackAsset: CatalogAssets.productImages(
                      product.name,
                      brandName: product.brand.name,
                    ).first,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned.directional(
                textDirection: TextDirection.ltr,
                top: 8.h,
                end: 8.w,
                child: CircleAvatar(
                  radius: 15.h,
                  backgroundColor: AppColors.whiteColor,
                  child: ProductFavoriteButton(
                    productId: product.id,
                    isFavorite: false, // TODO: Get from product entity or API
                  ),
                ),
              ),
            ],
          ),
          Gap(10.h),
          // Snoonu-style order: price (big) → product name → brand (small grey).
          ProductPriceText(
            product: product,
            currency: context.tr(LocaleKeys.product_qat),
            currentStyle: TextStyles.cairo14DarkBlueBold.copyWith(
              color: product.discount > 0
                  ? const Color(0xFF9F332B)
                  : Colors.black,
            ),
            oldStyle: TextStyles.cairo12BlackRegular.copyWith(
              color: AppColors.greyColor,
              fontSize: 10.sp,
            ),
          ),
          Gap(2.h),
          Text(
            product.name,
            style: TextStyles.cairo13BlackSemiBold.copyWith(
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            product.brand.name ?? '',
            style: TextStyles.cairo12BlackRegular.copyWith(
              color: const Color(0xFF666666),
              fontSize: 11.sp,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
