import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

// TODO: May be use the built in carousel slider package
class AppImageCarousel extends StatefulWidget {
  const AppImageCarousel({
    super.key,
    required this.imageUrls,
    this.fallbackAssetPaths = const [],
    this.onPageChanged,
  });
  final List<String> imageUrls;
  final List<String> fallbackAssetPaths;
  final ValueChanged<int>? onPageChanged;

  @override
  State<AppImageCarousel> createState() => _AppImageCarouselState();
}

class _AppImageCarouselState extends State<AppImageCarousel> {
  final PageController _pageController = PageController();
  int currentIndex = 0;

  @override
  void didUpdateWidget(AppImageCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The image set can change under us (e.g. switching color variant). Jump to
    // the first image so the page and dot indicator never point past the new
    // (possibly shorter) list.
    if (!listEquals(oldWidget.imageUrls, widget.imageUrls) ||
        !listEquals(oldWidget.fallbackAssetPaths, widget.fallbackAssetPaths)) {
      currentIndex = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pageController.hasClients) _pageController.jumpToPage(0);
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fallbackAssets = widget.fallbackAssetPaths.isEmpty
        ? CatalogAssets.productImages('')
        : widget.fallbackAssetPaths;
    final itemCount = widget.imageUrls.isEmpty
        ? fallbackAssets.length
        : widget.imageUrls.length;

    return Stack(
      children: [
        SizedBox(
          height: 520.h,
          width: double.infinity,
          child: PageView.builder(
            controller: _pageController,
            itemCount: itemCount,
            onPageChanged: (index) {
              setState(() {
                currentIndex = index;
              });
              widget.onPageChanged?.call(index);
            },
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              return CatalogAssetImage(
                imageUrl: widget.imageUrls.isEmpty
                    ? null
                    : widget.imageUrls[index],
                fallbackAsset: fallbackAssets[index % fallbackAssets.length],
                width: double.infinity,
                height: 520.h,
                fit: BoxFit.contain,
              );
            },
          ),
        ),
        Positioned(
          bottom: 12.h,
          left: 0,
          right: 0,
          child: Center(
            child: AnimatedSmoothIndicator(
              activeIndex: currentIndex.clamp(0, itemCount - 1),
              count: itemCount,
              effect: ExpandingDotsEffect(
                dotHeight: 7.r,
                dotWidth: 7.r,
                expansionFactor: 3,
                spacing: 5.w,
                dotColor: AppColors.greyColor.withValues(alpha: 0.7),
                activeDotColor: AppColors.mainDarkBlueColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
