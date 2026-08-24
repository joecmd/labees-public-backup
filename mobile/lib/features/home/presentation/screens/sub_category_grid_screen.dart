import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/models/category_model.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/features/cart/presentation/screens/cart_screen.dart';
import 'package:labees/features/home/presentation/widgets/category_tile.dart';

/// "SHOP NAME" grid — the second level of the category browser. Renders the
/// real backend subcategories of [parent] as a 3-column grid of square image
/// tiles. Tapping a tile opens the product listing filtered by that real
/// category id (so it matches what vendors assign).
@RoutePage()
class SubCategoryGridScreen extends StatelessWidget {
  const SubCategoryGridScreen({
    super.key,
    required this.parent,
    required this.subCategories,
  });

  static const String path = '/sub-category-grid';

  final CategoryModel parent;
  final List<CategoryModel> subCategories;

  @override
  Widget build(BuildContext context) {
    final String heading = (parent.name ?? parent.content ?? '').toUpperCase();
    final shopAll = context.tr(LocaleKeys.home_shopAll);

    // "Shop All" (the parent itself) first, then the real subcategories.
    final tiles = <CategoryModel>[
      CategoryModel(
        id: parent.id,
        name: shopAll,
        slug: parent.slug,
        imageUrl: parent.imageUrl,
      ),
      ...subCategories,
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: LabeesAppBar(
                  title: 'SHOP $heading',
                  actions: [
                    GestureDetector(
                      onTap: () => context.router.pushPath(CartScreen.path),
                      child: Icon(
                        CupertinoIcons.bag,
                        size: 26.sp,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 6.h, bottom: 20.h),
                child: Text(
                  heading == 'KIDS' ? 'KIDS' : 'CLOTHING',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black,
                    fontFamily: 'Cairo',
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 16.h,
                  crossAxisSpacing: 4.w,
                  childAspectRatio: .82,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final cat = tiles[index];
                  final isShopAll = index == 0;
                  return CategoryTile(
                    name: isShopAll ? shopAll : (cat.content ?? cat.name ?? ''),
                    imageUrl: cat.imageUrl,
                    onTap: () {
                      context.router.push(
                        CategoryProductsRoute(
                          title: isShopAll
                              ? heading
                              : (cat.name ?? '').toUpperCase(),
                          searchQuery: isShopAll
                              ? (parent.id == null ? parent.slug : null)
                              : (cat.id == null ? cat.slug : null),
                          parentCategoryId: isShopAll && parent.id != null
                              ? parent.id
                              : null,
                          subCategoryId: !isShopAll && cat.id != null
                              ? cat.id
                              : null,
                        ),
                      );
                    },
                  );
                }, childCount: tiles.length),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
