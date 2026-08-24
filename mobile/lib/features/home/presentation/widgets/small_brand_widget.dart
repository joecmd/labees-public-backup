import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/brands/presentation/widgets/brand_follow_button.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';

class SmallBrandWidget extends StatefulWidget {
  const SmallBrandWidget({super.key, required this.brand});
  final BrandModel brand;

  @override
  State<SmallBrandWidget> createState() => _SmallBrandWidgetState();
}

class _SmallBrandWidgetState extends State<SmallBrandWidget> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.router.push(BrandProfileRoute(brand: widget.brand));
      },
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          width: 240.w,
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.blackColor.withAlpha(25),
                blurRadius: 4,
                spreadRadius: 0,
                offset: const Offset(0, 0),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Container(
                  height: 240.h,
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
              ),
              Gap(16.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.brand.name ?? "",
                      style: TextStyles.cairo16DarkBlueMedium,
                    ),
                    Text(
                      widget.brand.description ?? "",
                      style: TextStyles.cairo14greyBlueRegular,
                      maxLines: 1,
                    ),
                    Gap(16.h),
                    BrandFollowButton(
                      brandId: widget.brand.id!,
                      isFollowing:
                          false, // TODO: Initial state - adjust based on brand data if needed
                      isCompact: true,
                    ),
                    Gap(16.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
