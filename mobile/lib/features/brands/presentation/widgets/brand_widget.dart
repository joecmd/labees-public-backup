import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/brands/presentation/widgets/brand_follow_button.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';

class BrandWidget extends StatefulWidget {
  const BrandWidget({super.key, required this.brand});
  final BrandModel brand;

  @override
  State<BrandWidget> createState() => _BrandWidgetState();
}

class _BrandWidgetState extends State<BrandWidget> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      child: GestureDetector(
        onTap: () {
          context.router.push(BrandProfileRoute(brand: widget.brand));
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 200.h,
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: CatalogAssetImage(
                imageUrl: widget.brand.displayImageUrl,
                fallbackAsset: CatalogAssets.brand(widget.brand.name),
                fit: BoxFit.cover,
                width: 240.w,
                height: 240.w,
              ),
            ),
            Gap(16.h),
            Text(
              widget.brand.name ?? "",
              style: TextStyles.cairo16DarkBlueMedium,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.brand.description ?? "",
                    style: TextStyles.cairo14greyBlueRegular,
                  ),
                ),
                Gap(10.w),
                BrandFollowButton(
                  brandId: widget.brand.id!,
                  isFollowing:
                      false, // TODO: Initial state - adjust based on brand data if needed
                  isCompact: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
