import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/models/product_model.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/centered_empty_state.dart';
import 'package:labees/features/home/presentation/cubits/home_cubit.dart';
import 'package:labees/features/home/presentation/widgets/product_widget.dart';
import 'package:labees/features/product/presentation/cubits/product_cubit.dart';

class ExploreProductsGrid extends StatelessWidget {
  const ExploreProductsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ProductCubit>(),
      child: SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        sliver: PagedSliverGrid<int, ProductModel>(
          pagingController: context
              .read<HomeCubit>()
              .exploreProductsPagingController,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12.h,
            crossAxisSpacing: 10.w,
            // Product source images and two text rows need the same tall card
            // budget as the Pronto two-column catalogue. This also remains
            // safe when Android's accessibility font scale is increased.
            childAspectRatio: 0.47,
          ),
          builderDelegate: PagedChildBuilderDelegate<ProductModel>(
            itemBuilder: (context, item, index) {
              return ProductWidget(product: item.toEntity());
            },
            firstPageErrorIndicatorBuilder: (context) => Center(
              child: Text(
                context.tr(LocaleKeys.product_failedToLoadProducts),
                style: TextStyles.cairo16GreyBlueRegular,
              ),
            ),
            firstPageProgressIndicatorBuilder: (context) => Center(
              child: CircularProgressIndicator(
                color: AppColors.mainDarkBlueColor,
              ),
            ),
            newPageProgressIndicatorBuilder: (context) => Center(
              child: CircularProgressIndicator(
                color: AppColors.mainDarkBlueColor,
              ),
            ),
            noItemsFoundIndicatorBuilder: (context) => CenteredEmptyState(
              message: context.tr(LocaleKeys.home_brandsComingSoon),
            ),
          ),
        ),
      ),
    );
  }
}
