import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/models/product_model.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';
import 'package:labees/core/widgets/product_price_text.dart';

class BrandCategoryProduct extends StatefulWidget {
  const BrandCategoryProduct({super.key, required this.product});
  final ProductModel product;

  @override
  State<BrandCategoryProduct> createState() => _BrandCategoryProductState();
}

class _BrandCategoryProductState extends State<BrandCategoryProduct> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Open the product page (this row was previously non-interactive).
        context.router.push(ProductRoute(product: widget.product.toEntity()));
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRect(
              child: CatalogAssetImage(
                imageUrl: (widget.product.imagePaths?.isNotEmpty ?? false)
                    ? widget.product.imagePaths!.first
                    : null,
                fallbackAsset: CatalogAssets.productImages(
                  widget.product.name ?? '',
                  brandName: widget.product.brand?.name,
                ).first,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
          ),
          Gap(8.h),
          ProductPriceText(
            product: widget.product.toEntity(),
            currentStyle: TextStyles.cairo16BlackBold,
            oldStyle: TextStyles.cairo12BlackRegular.copyWith(
              color: AppColors.greyColor,
            ),
          ),
          Gap(2.h),
          Text(
            widget.product.name ?? '',
            style: TextStyles.cairo14DarkBlueBold,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            widget.product.brand?.name ?? '',
            style: TextStyles.cairo14greyBlueRegular,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
