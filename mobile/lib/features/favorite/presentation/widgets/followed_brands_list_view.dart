import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/favorite/data/models/followed_brands_response_model.dart';
import 'package:labees/features/favorite/presentation/widgets/followed_brand.dart';

class FollowedBrandsListView extends StatelessWidget {
  const FollowedBrandsListView({super.key, required this.pagingController});

  final PagingController<int, FollowedBrandModel> pagingController;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 285.h,
      child: PagedListView<int, FollowedBrandModel>.separated(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        scrollDirection: Axis.horizontal,
        pagingController: pagingController,
        builderDelegate: PagedChildBuilderDelegate<FollowedBrandModel>(
          itemBuilder: (context, item, index) => FollowedBrand(brand: item),
          noItemsFoundIndicatorBuilder: (context) => Center(
            child: Text(
              'No followed brands yet',
              style: TextStyles.cairo14DarkBlueMedium,
            ),
          ),
          firstPageErrorIndicatorBuilder: (context) => Center(
            child: Text(
              'Failed to load brands',
              style: TextStyles.cairo14DarkBlueMedium,
            ),
          ),
        ),
        separatorBuilder: (context, index) => Gap(16.w),
      ),
    );
  }
}
