import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/features/home/data/models/banner_model.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/features/home/presentation/cubits/home_cubit.dart';
import 'package:labees/features/home/presentation/cubits/home_state.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class HomeBannerSection extends StatelessWidget {
  const HomeBannerSection({super.key});

  void _handleBannerTap(BannerModel banner, BuildContext context) {
    if (banner.action == null) return;

    final actionType = banner.action!.type;
    final entityId = banner.action!.entityId;

    if (entityId == null) return;

    switch (actionType) {
      case 'brand':
        // Navigate to brand profile with minimal brand model
        context.router.push(BrandProfileRoute(brand: BrandModel(id: entityId)));
        break;
      case 'product':
        // Navigate to product details with minimal product entity
        context.router.push(
          ProductRoute(
            product: ProductEntity(
              id: entityId,
              name: '',
              description: '',
              originalPrice: 0,
              price: 0,
              discount: 0,
              discountType: '',
              brand: BrandModel(),
              imagePaths: [],
              variants: [],
              indexes: ProductVariantsIndexes(colors: {}, sizes: {}),
            ),
          ),
        );
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (previous, current) =>
          current is HomeBannersLoaded ||
          current is HomeBannersLoading ||
          current is HomeBannersError,
      builder: (context, state) {
        return state.maybeWhen(
          bannersLoading: () => SizedBox(
            height: 300.h,
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.mainDarkBlueColor,
              ),
            ),
          ),
          bannersError: (message) => const _BannerFallback(index: 0),
          orElse: () => const SizedBox.shrink(),
          bannersLoaded: (banners) {
            if (banners.isEmpty) return const _BannerFallback(index: 0);
            final bannerPageController = context
                .read<HomeCubit>()
                .bannerPageController;
            return SizedBox(
              height: 300.h,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  PageView.builder(
                    controller: bannerPageController,
                    itemCount: banners.length,
                    itemBuilder: (context, index) {
                      final banner = banners[index];
                      return GestureDetector(
                        onTap: () => _handleBannerTap(banner, context),
                        child: CatalogAssetImage(
                          imageUrl: banner.imageUrl,
                          fallbackAsset: CatalogAssets.banner(index),
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      );
                    },
                  ),
                  Positioned(
                    bottom: 14.h,
                    child: SmoothPageIndicator(
                      controller: bannerPageController,
                      count: banners.length,
                      effect: ExpandingDotsEffect(
                        dotHeight: 3.h,
                        dotWidth: 26.w,
                        spacing: 5.w,
                        activeDotColor: Colors.white,
                        dotColor: Colors.white54,
                        expansionFactor: 1.7,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _BannerFallback extends StatelessWidget {
  const _BannerFallback({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300.h,
      child: Image.asset(
        CatalogAssets.banner(index),
        fit: BoxFit.cover,
        width: double.infinity,
      ),
    );
  }
}
