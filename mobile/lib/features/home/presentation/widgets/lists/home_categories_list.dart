import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';
import 'package:labees/core/models/category_model.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';

class HomeCategoriesList extends StatefulWidget {
  const HomeCategoriesList({super.key, required this.categories});
  final List<CategoryModel> categories;

  @override
  State<HomeCategoriesList> createState() => _HomeCategoriesListState();
}

class _HomeCategoriesListState extends State<HomeCategoriesList> {
  @override
  Widget build(BuildContext context) {
    final categories = widget.categories.where((category) {
      final slug = category.slug?.trim().toLowerCase();
      final title = (category.content ?? category.name ?? '').trim();
      return category.id != null &&
          category.isActive != false &&
          title.isNotEmpty &&
          slug != 'test' &&
          slug != 'yumm';
    }).toList();
    if (categories.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 180.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final title = category.content ?? category.name ?? '';
          return Semantics(
            button: true,
            label: title,
            child: InkWell(
              borderRadius: BorderRadius.circular(10.r),
              onTap: () {
                context.router.push(
                  CategoryProductsRoute(
                    title: title.toUpperCase(),
                    parentCategoryId: category.id,
                  ),
                );
              },
              child: SizedBox(
                width: 112.w,
                child: Column(
                  children: [
                    Container(
                      width: 112.w,
                      height: 142.h,
                      decoration: BoxDecoration(
                        color: AppColors.offWhiteColor,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _CategoryImage(category: category),
                    ),
                    Gap(8.h),
                    Expanded(
                      child: Text(
                        title.toUpperCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyles.cairo12BlackRegular.copyWith(
                          height: 1.15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        separatorBuilder: (_, _) => Gap(12.w),
      ),
    );
  }
}

class _CategoryImage extends StatelessWidget {
  const _CategoryImage({required this.category});

  final CategoryModel category;

  @override
  Widget build(BuildContext context) {
    return CatalogAssetImage(
      imageUrl: category.imageUrl,
      fallbackAsset: CatalogAssets.category(
        slug: category.slug,
        name: category.content ?? category.name,
      ),
      fit: BoxFit.cover,
    );
  }
}
