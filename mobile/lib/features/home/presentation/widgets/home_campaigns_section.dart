import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/home/data/models/home_section_entry_model.dart';
import 'package:labees/features/home/presentation/cubits/curated_home_cubit.dart';

class HomeCampaignsSection extends StatelessWidget {
  const HomeCampaignsSection({super.key});
  static const bool _showSaleCampaign = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CuratedHomeCubit, CuratedHomeState>(
      builder: (context, state) {
        final campaign =
            state is CuratedHomeLoaded && state.data.curatedCampaign.isNotEmpty
            ? state.data.curatedCampaign.first
            : null;
        return Column(
          children: [
            _CampaignCard(
              asset: CatalogAssets.banner(1),
              imageUrl: campaign?.imageUrl,
              eyebrow: 'THE LABEES EDIT',
              title: 'CURATED BY LABEES',
              onTap: () => _openCampaign(context, campaign),
            ),
            if (_showSaleCampaign) ...[
              Gap(12.h),
              _CampaignCard(
                asset: CatalogAssets.banner(2),
                eyebrow: 'LIMITED-TIME OFFERS',
                title: 'ON SALE',
                onTap: () => context.router.push(
                  CategoryProductsRoute(title: 'ON SALE'),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  void _openCampaign(BuildContext context, HomeSectionEntryModel? campaign) {
    final product = campaign?.product;
    if (product != null) {
      context.router.push(ProductRoute(product: product.toEntity()));
      return;
    }
    context.router.push(CategoryProductsRoute(title: 'CURATED BY LABEES'));
  }
}

class _CampaignCard extends StatelessWidget {
  const _CampaignCard({
    required this.asset,
    this.imageUrl,
    required this.eyebrow,
    required this.title,
    required this.onTap,
  });
  final String asset;
  final String? imageUrl;
  final String eyebrow;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.zero,
      child: SizedBox(
        height: 270.h,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CatalogAssetImage(
              imageUrl: imageUrl,
              fallbackAsset: asset,
              fit: BoxFit.cover,
            ),
            Container(
              padding: EdgeInsets.all(24.r),
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xB8000000)],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    eyebrow,
                    textAlign: TextAlign.center,
                    style: TextStyles.cairo12BlackRegular.copyWith(
                      color: Colors.white,
                      letterSpacing: 1.3,
                    ),
                  ),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyles.cairo22DarkBlueBold.copyWith(
                      color: Colors.white,
                      fontSize: 27.sp,
                    ),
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
