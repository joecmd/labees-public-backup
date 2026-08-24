import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/favorite/data/models/favorite_product_model.dart';
import 'package:labees/features/favorite/presentation/widgets/favorite_product.dart';

// Updated favorite products list view with pagination
// Part of Phase 6 — User Story 3: View & Manage Favorite Products (T065)

class FavoriteProductsListView extends StatelessWidget {
  const FavoriteProductsListView({super.key, required this.pagingController});

  final PagingController<int, FavoriteProductModel> pagingController;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 330.h,
      child: PagedListView<int, FavoriteProductModel>(
        pagingController: pagingController,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        builderDelegate: PagedChildBuilderDelegate<FavoriteProductModel>(
          itemBuilder: (context, item, index) => Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: FavoriteProduct(product: item),
          ),
          noItemsFoundIndicatorBuilder: (context) => Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                'No favorite products yet',
                textAlign: TextAlign.center,
                style: TextStyles.cairo14DarkBlueMedium,
              ),
            ),
          ),
          firstPageErrorIndicatorBuilder: (context) => Center(
            child: Text(
              'Failed to load favorites',
              style: TextStyles.cairo14DarkBlueMedium,
            ),
          ),
          firstPageProgressIndicatorBuilder: (context) => const Center(
            child: CircularProgressIndicator(
              color: AppColors.mainDarkBlueColor,
            ),
          ),
        ),
      ),
    );
  }
}
