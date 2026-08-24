import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/favorite/data/models/favorite_product_model.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';
import 'package:labees/core/helpers/product_pricing.dart';
import 'package:labees/core/widgets/product_price_text.dart';

// Favorite product card widget
// Updated for Phase 6 — User Story 3: View & Manage Favorite Products

class FavoriteProduct extends StatelessWidget {
  const FavoriteProduct({super.key, required this.product});
  final FavoriteProductModel product;

  @override
  Widget build(BuildContext context) {
    // Create a minimal ProductEntity for navigation
    // Full product details will be loaded on the product screen
    final productEntity = ProductEntity(
      id: product.id,
      name: product.name,
      description: '',
      originalPrice: product.originalPrice,
      price:
          product.originalPrice *
          (1 -
              productDiscountRate(
                originalPrice: product.originalPrice,
                discount: product.discount ?? 0,
                discountType: product.discountType ?? '',
              )),
      discount: product.discount ?? 0,
      discountType: product.discountType ?? '',
      brand: BrandModel(name: product.brand.name, id: product.brand.id),
      imagePaths: product.imagePaths,
      variants: [],
      indexes: ProductVariantsIndexes(colors: {}, sizes: {}),
    );

    return GestureDetector(
      onTap: () {
        context.router.push(ProductRoute(product: productEntity));
      },
      child: SizedBox(
        height: 330.h,
        width: 210.w,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRect(
              child: CatalogAssetImage(
                imageUrl:
                    product.imagePaths.isNotEmpty ? product.imagePaths.first : null,
                fallbackAsset: CatalogAssets.productImages(
                  product.name,
                  brandName: product.brand.name,
                ).first,
                fit: BoxFit.cover,
                width: 210.w,
                height: 255.h,
              ),
            ),
            Gap(8.h),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProductPriceText(
                    product: productEntity,
                    currentStyle: TextStyles.cairo18BlackBold,
                    oldStyle: TextStyles.cairo14greyBlueRegular,
                  ),
                  Text(
                    product.name,
                    style: TextStyles.cairo16BlackMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    product.brand.name,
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
