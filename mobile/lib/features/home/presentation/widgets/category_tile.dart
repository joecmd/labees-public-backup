import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';
import 'package:labees/core/themes/styles.dart';

enum CategoryTileLayout { editorial, banner }

/// Product-led category photography. Editorial cards match the catalogue
/// reference; banners are reserved for the empty search/browse landing page.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.onTap,
    this.selected = false,
    this.layout = CategoryTileLayout.editorial,
  });

  final String name;
  final String? imageUrl;
  final VoidCallback onTap;
  final bool selected;
  final CategoryTileLayout layout;

  @override
  Widget build(BuildContext context) {
    if (layout == CategoryTileLayout.banner) {
      return Semantics(
        button: true,
        label: name,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            height: 154.h,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _EditorialImage(imageUrl: imageUrl, name: name),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Colors.black54, Colors.transparent],
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 18.w,
                  bottom: 16.h,
                  child: Text(
                    name.toUpperCase(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21.sp,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: _EditorialImage(imageUrl: imageUrl, name: name),
            ),
            Gap(6.h),
            Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyles.cairo13BlackSemiBold.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.w400,
                height: 1.15,
              ),
            ),
            if (selected) ...[
              Gap(4.h),
              Center(
                child: Container(width: 34.w, height: 2.h, color: Colors.black),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EditorialImage extends StatelessWidget {
  const _EditorialImage({required this.imageUrl, required this.name});

  final String? imageUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    return CatalogAssetImage(
      imageUrl: imageUrl,
      fallbackAsset: CatalogAssets.category(name: name),
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
    );
  }
}
