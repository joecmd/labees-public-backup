import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/brands/presentation/cubits/brands_cubit.dart';
import 'package:labees/features/brands/presentation/cubits/brands_state.dart';
import 'package:labees/features/brands/presentation/widgets/brand_categories_tab_bar.dart';
import 'package:labees/features/brands/presentation/widgets/lists/brand_main_category_list_view.dart';

class BrandMainCategories extends StatelessWidget {
  const BrandMainCategories({super.key, required this.brandId});
  final String brandId;

  @override
  Widget build(BuildContext context) {
    final PageController pageController = PageController(initialPage: 0);
    return BlocBuilder<BrandsCubit, BrandsState>(
      buildWhen: (previous, current) =>
          current is BrandCategoriesLoading ||
          current is BrandCategoriesSuccess ||
          current is BrandCategoriesError,
      builder: (context, state) {
        return state.maybeWhen(
          brandCategoriesLoading: () {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.mainDarkBlueColor,
              ),
            );
          },
          brandCategoriesSuccess: (data) {
            return Column(
              children: [
                BrandCategoriesTabBar(
                  pageController: pageController,
                  categories: data.data?.categories ?? [],
                ),
                Expanded(
                  child: PageView(
                    controller: pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: data.data?.categories
                            ?.map((category) => BrandMainCategoryListView(
                                  category: category,
                                  brandId: brandId,
                                ))
                            .toList() ??
                        [const SizedBox.shrink()],
                  ),
                ),
              ],
            );
          },
          brandCategoriesError: (message) {
            return Center(
              child: Text(message, style: TextStyles.cairo16DarkBlueMedium),
            );
          },
          orElse: () {
            return SizedBox.shrink();
          },
        );
      },
    );
  }
}
