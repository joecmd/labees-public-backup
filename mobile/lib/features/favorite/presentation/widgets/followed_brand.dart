import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/favorite/data/models/followed_brands_response_model.dart';
import 'package:labees/core/helpers/image_url_helper.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';

class FollowedBrand extends StatelessWidget {
  const FollowedBrand({super.key, required this.brand});
  final FollowedBrandModel brand;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Convert FollowedBrandModel to BrandModel for navigation
        final brandModel = BrandModel(
          id: brand.id,
          name: brand.name,
          imageUrl: ImageHelper.getFullImageUrl(brand.logoUrl),
        );
        context.router.push(BrandProfileRoute(brand: brandModel));
      },
      child: SizedBox(
        height: 285.h,
        width: 200.w,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRect(
              child: CatalogAssetImage(
                imageUrl: brand.logoUrl,
                fallbackAsset: CatalogAssets.brand(brand.name),
                fit: BoxFit.cover,
                width: 200.w,
                height: 210.h,
              ),
            ),
            Gap(16.h),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  brand.name,
                  style: TextStyles.cairo18BlackMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text("Following", style: TextStyles.cairo16GreyMedium),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
