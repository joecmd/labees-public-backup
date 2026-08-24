import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/image_url_helper.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/product_price_text.dart';
import 'package:labees/features/home/data/models/home_section_entry_model.dart';
import 'package:labees/features/home/presentation/cubits/curated_home_cubit.dart';

class CuratedHomeSections extends StatelessWidget {
  const CuratedHomeSections({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        BlocBuilder<CuratedHomeCubit, CuratedHomeState>(
          builder: (context, state) {
            // Do not render a local/demo brand list while the API is loading
            // or unavailable. Public brand content must come from onboarded
            // records returned by the backend only.
            if (state is! CuratedHomeLoaded) {
              return const SizedBox.shrink();
            }
            final data = state.data;
            return Column(
              children: [
                if (data.hotPicks.isNotEmpty) ...[
                  _ProductSection(
                    title: context.tr(LocaleKeys.home_hotPicks),
                    entries: data.hotPicks,
                  ),
                  Gap(34.h),
                ],
                if (data.popularBrands.isNotEmpty)
                  _PopularBrands(entries: data.popularBrands)
                else
                  const SizedBox.shrink(),
                Gap(34.h),
                if (data.latestDrops.isNotEmpty) ...[
                  _ProductSection(
                    title: context.tr(LocaleKeys.home_latestDrops),
                    entries: data.latestDrops,
                  ),
                  Gap(34.h),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ProductSection extends StatelessWidget {
  const _ProductSection({required this.title, required this.entries});

  final String title;
  final List<HomeSectionEntryModel> entries;

  @override
  Widget build(BuildContext context) {
    final visibleEntries = entries
        .where((entry) => entry.product != null)
        .toList();
    if (visibleEntries.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(title: title),
        Gap(16.h),
        SizedBox(
          height: 305.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            scrollDirection: Axis.horizontal,
            itemCount: visibleEntries.length,
            separatorBuilder: (_, _) => Gap(16.w),
            itemBuilder: (context, index) =>
                _CuratedProductCard(entry: visibleEntries[index]),
          ),
        ),
      ],
    );
  }
}

class _CuratedProductCard extends StatelessWidget {
  const _CuratedProductCard({required this.entry});

  final HomeSectionEntryModel entry;

  @override
  Widget build(BuildContext context) {
    final productModel = entry.product!;
    final product = productModel.toEntity();
    final imagePath = entry.imageUrl?.isNotEmpty == true
        ? entry.imageUrl!
        : productModel.imagePaths?.isNotEmpty == true
        ? productModel.imagePaths!.first
        : '';
    final hasOffer =
        product.discount > 0 && product.price < product.originalPrice;

    return SizedBox(
      width: 166.w,
      child: InkWell(
        onTap: () => context.router.push(ProductRoute(product: product)),
        borderRadius: BorderRadius.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRect(
              child: SizedBox(
                width: 166.w,
                height: 222.h,
                child: _SourceImage(path: imagePath, fit: BoxFit.contain),
              ),
            ),
            Gap(10.h),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.cairo15BlackBold.copyWith(color: Colors.black),
            ),
            Text(
              product.brand.name ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.cairo14greyBlueRegular.copyWith(
                color: const Color(0xFF666666),
              ),
            ),
            Gap(2.h),
            ProductPriceText(
              product: product,
              currency: context.tr(LocaleKeys.product_qat),
              currentStyle: TextStyles.cairo16BlackBold.copyWith(
                color: hasOffer ? AppColors.redColor : AppColors.blackColor,
              ),
              oldStyle: TextStyles.cairo12BlackRegular.copyWith(
                color: AppColors.greyColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: TextStyles.cairo22DarkBlueBold.copyWith(
                color: Colors.black,
              ),
            ),
          ),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 18.sp,
            color: Colors.black,
          ),
        ],
      ),
    );
  }
}

class _PopularBrands extends StatelessWidget {
  const _PopularBrands({required this.entries});

  final List<HomeSectionEntryModel> entries;

  @override
  Widget build(BuildContext context) {
    final brands = entries.where((entry) => entry.brand != null).toList();
    if (brands.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(title: context.tr(LocaleKeys.home_popularBrandsQatar)),
        Gap(16.h),
        SizedBox(
          height: 124.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            scrollDirection: Axis.horizontal,
            itemCount: brands.length,
            separatorBuilder: (_, _) => Gap(12.w),
            itemBuilder: (context, index) {
              final entry = brands[index];
              final brand = entry.brand!;
              final image =
                  entry.imageUrl ??
                  brand.logoUrl ??
                  brand.imageUrl ??
                  brand.coverUrl ??
                  entry.imageUrl;
              return InkWell(
                onTap: () =>
                    context.router.push(BrandProfileRoute(brand: brand)),
                borderRadius: BorderRadius.circular(14.r),
                child: SizedBox(
                  width: 132.w,
                  child: _BrandBox(
                    name: brand.name ?? '',
                    image: CatalogAssetImage(
                      imageUrl: image,
                      fallbackAsset: CatalogAssets.brand(brand.name),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BrandBox extends StatelessWidget {
  const _BrandBox({required this.name, required this.image});

  final String name;
  final Widget image;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFE1E4E8)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(10.r),
              child: SizedBox.expand(child: image),
            ),
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 7.h),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFE9EBEE))),
            ),
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyles.cairo12BlackRegular.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceImage extends StatelessWidget {
  const _SourceImage({required this.path, required this.fit});

  final String path;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: ImageHelper.getFullImageUrl(path),
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      placeholder: (_, _) => Container(
        color: AppColors.offWhiteColor,
        alignment: Alignment.center,
        child: SizedBox.square(
          dimension: 24.r,
          child: const CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      errorWidget: (_, _, _) => Container(
        color: AppColors.offWhiteColor,
        alignment: Alignment.center,
        child: Icon(
          Icons.image_not_supported_outlined,
          color: AppColors.greyColor,
          size: 34.sp,
        ),
      ),
    );
  }
}
