import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/widgets/product_price_text.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/features/product/presentation/cubits/product_cubit.dart';
import 'package:labees/features/product/presentation/widgets/product_favorite_button.dart';

/// One full-height page in the vertical Discover feed. Product photos page
/// horizontally inside it, while vertical gestures remain owned by the feed.
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key, required this.product});

  final ProductEntity product;

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  late final PageController _imageController;
  Timer? _slideshowTimer;
  int _imageIndex = 0;
  bool _isFavorite = false;
  bool _showLikeBurst = false;

  List<String> get _images => widget.product.imagePaths.isEmpty
      ? const <String>[]
      : widget.product.imagePaths;
  List<String> get _fallbackImages => CatalogAssets.productImages(
        widget.product.name,
        brandName: widget.product.brand.name,
      );
  int get _imageCount => _images.isEmpty ? _fallbackImages.length : _images.length;

  @override
  void initState() {
    super.initState();
    _imageController = PageController();
    _startSlideshow();
  }

  @override
  void didUpdateWidget(covariant DiscoverPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.id != widget.product.id) {
      _imageIndex = 0;
      if (_imageController.hasClients) _imageController.jumpToPage(0);
      _startSlideshow();
    }
  }

  void _startSlideshow() {
    _slideshowTimer?.cancel();
    if (_imageCount < 2) return;
    _slideshowTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_imageController.hasClients) return;
      final next = (_imageIndex + 1) % _imageCount;
      _imageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  void _likeFromDoubleTap() {
    if (!_isFavorite) {
      context.read<ProductCubit>().toggleFavorite(widget.product.id, false);
    }
    setState(() => _showLikeBurst = true);
    Future<void>.delayed(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _showLikeBurst = false);
    });
  }

  @override
  void dispose() {
    _slideshowTimer?.cancel();
    _imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final hasBrand = (product.brand.id ?? '').isNotEmpty;

    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onDoubleTap: _likeFromDoubleTap,
          child: _ProductImages(
            images: _images,
            fallbackAssets: _fallbackImages,
            controller: _imageController,
            onPageChanged: (index) => setState(() => _imageIndex = index),
          ),
        ),
        const IgnorePointer(child: _ReadabilityGradient()),
        IgnorePointer(
          child: Center(
            child: AnimatedOpacity(
              opacity: _showLikeBurst ? 1 : 0,
              duration: const Duration(milliseconds: 150),
              child: Icon(
                Icons.favorite,
                color: Colors.white,
                size: 94.sp,
                shadows: const [Shadow(color: Colors.black45, blurRadius: 18)],
              ),
            ),
          ),
        ),

        // The product detail page's former quick controls now live where they
        // belong: midway down the far-right edge of the scrolling feed.
        SafeArea(
          child: Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsetsDirectional.only(end: 14.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _FeedAction(
                    color: Colors.white,
                    child: ProductFavoriteButton(
                      productId: product.id,
                      isFavorite: _isFavorite,
                      onChanged: (value) => setState(() => _isFavorite = value),
                    ),
                  ),
                  Gap(12.h),
                  _FeedAction(
                    icon: Icons.home_outlined,
                    onTap: () => context.router.replaceAll([
                      const BottomNavigationBarRoute(children: [HomeRoute()]),
                    ]),
                  ),
                  Gap(12.h),
                  _FeedAction(
                    icon: Icons.open_in_full_rounded,
                    onTap: () =>
                        context.router.push(ProductRoute(product: product)),
                  ),
                ],
              ),
            ),
          ),
        ),

        SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 20.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_imageCount > 1) ...[
                    Center(
                      child: _BluePageDots(
                        count: _imageCount,
                        activeIndex: _imageIndex,
                      ),
                    ),
                    Gap(14.h),
                  ],
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        context.router.push(ProductRoute(product: product)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProductPriceText(
                          product: product,
                          currentStyle: TextStyle(
                            color: Colors.white,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w800,
                          ),
                          oldStyle: TextStyle(
                            color: Colors.white70,
                            fontSize: 13.sp,
                          ),
                        ),
                        Gap(2.h),
                        Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (product.description.trim().isNotEmpty)
                          Text(
                            product.description.trim(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13.sp,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Gap(14.h),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.brand.name ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (hasBrand)
                        TextButton.icon(
                          onPressed: () => context.router.push(
                            BrandProfileRoute(brand: product.brand),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: AppColors.mainDarkBlueColor,
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 9.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                          ),
                          icon: Icon(Icons.storefront_outlined, size: 18.sp),
                          label: Text(
                            context.tr(LocaleKeys.product_goToStore),
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductImages extends StatelessWidget {
  const _ProductImages({
    required this.images,
    required this.fallbackAssets,
    required this.controller,
    required this.onPageChanged,
  });

  final List<String> images;
  final List<String> fallbackAssets;
  final PageController controller;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final count = images.isEmpty ? fallbackAssets.length : images.length;
    return PageView.builder(
      controller: controller,
      scrollDirection: Axis.horizontal,
      itemCount: count,
      onPageChanged: onPageChanged,
      itemBuilder: (context, index) => CatalogAssetImage(
        imageUrl: images.isEmpty ? null : images[index],
        fallbackAsset: fallbackAssets[index % fallbackAssets.length],
        fit: BoxFit.cover,
      ),
    );
  }
}

class _BluePageDots extends StatelessWidget {
  const _BluePageDots({required this.count, required this.activeIndex});
  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        count,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: EdgeInsets.symmetric(horizontal: 3.w),
          width: index == activeIndex ? 22.w : 7.w,
          height: 7.h,
          decoration: BoxDecoration(
            color: index == activeIndex
                ? AppColors.mainDarkBlueColor
                : AppColors.mainDarkBlueColor.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
      ),
    );
  }
}

class _FeedAction extends StatelessWidget {
  const _FeedAction({this.icon, this.onTap, this.child, this.color});
  final IconData? icon;
  final VoidCallback? onTap;
  final Widget? child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color ?? AppColors.mainDarkBlueColor,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: 48.r,
          child: Center(
            child: child ?? Icon(icon, color: Colors.white, size: 23.sp),
          ),
        ),
      ),
    );
  }
}

class _ReadabilityGradient extends StatelessWidget {
  const _ReadabilityGradient();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.transparent,
            Colors.black.withValues(alpha: 0.78),
          ],
          stops: const [0, 0.56, 1],
        ),
      ),
    );
  }
}
