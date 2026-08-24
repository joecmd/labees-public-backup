import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/models/category_model.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/services/fashion_interaction_service.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_form_field.dart';
import 'package:labees/features/home/presentation/cubits/home_cubit.dart';
import 'package:labees/features/home/presentation/cubits/home_state.dart';
import 'package:labees/features/home/presentation/widgets/category_tile.dart';
import 'package:labees/features/home/presentation/widgets/lists/search_brands_list.dart';
import 'package:labees/features/home/presentation/widgets/lists/search_products_grid.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/localization/locale_keys.g.dart';

/// Category-first browser (replaces the old plain search screen). A search
/// field sits on top; with an empty query we show the top-level "SHOP"
/// category banners built from the REAL backend category tree (so vendors and
/// users share one taxonomy); typing switches to the existing brand + product
/// search results. Guest-safe — no gating here.
@RoutePage()
class HomeSearchScreen extends StatefulWidget implements AutoRouteWrapper {
  const HomeSearchScreen({super.key});
  static const String path = '/home-search';

  @override
  State<HomeSearchScreen> createState() => _HomeSearchScreenState();

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<HomeCubit>()..loadCategories(),
      child: this,
    );
  }
}

class _HomeSearchScreenState extends State<HomeSearchScreen> {
  bool _hasQuery = false;

  @override
  void initState() {
    super.initState();
    HomeCubit.searchController.clear();
  }

  @override
  void dispose() {
    HomeCubit.searchController.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  Gap(20.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 22.w),
                    child: Hero(
                      tag: kHomeSearchTag,
                      child: Material(
                        type: MaterialType.transparency,
                        child: AppTextFormField(
                          controller: HomeCubit.searchController,
                          autoFocus: false,
                          hintText: context.tr(
                            LocaleKeys.home_searchPlaceholder,
                          ),
                          hintStyle: TextStyles.cairo15GreyRegular,
                          preffixWidget: Icon(
                            CupertinoIcons.search,
                            size: 24.sp,
                            color: AppColors.greyColor,
                          ),
                          fillColor: AppColors.offWhiteColor,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: BorderSide.none,
                          ),
                          onTextChangingStops: (value) {
                            final hasQuery = value.trim().isNotEmpty;
                            if (hasQuery) {
                              context.read<HomeCubit>().search(value);
                              unawaited(
                                FashionInteractionService.instance.track(
                                  'search',
                                  query: value,
                                  sourceSurface: 'search',
                                ),
                              );
                            }
                            if (hasQuery != _hasQuery) {
                              setState(() => _hasQuery = hasQuery);
                            }
                          },
                          validator: (value) => null,
                        ),
                      ),
                    ),
                  ),
                  Gap(20.h),
                  if (_hasQuery) const SearchBrandsList(),
                  if (_hasQuery) Gap(20.h),
                ],
              ),
            ),
            if (_hasQuery) const SearchProductsGrid() else const _ShopBanners(),
          ],
        ),
      ),
    );
  }
}

/// Vertical list of top-level "SHOP" banners (empty-query state), one per real
/// root category from the backend.
class _ShopBanners extends StatelessWidget {
  const _ShopBanners();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (previous, current) =>
          current is HomeCategoriesLoaded ||
          current is HomeCategoriesLoading ||
          current is HomeCategoriesError,
      builder: (context, state) {
        return state.maybeWhen(
          categoriesError: (message) => SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Center(
                child: Text(message, style: TextStyles.cairo16GreyBlueRegular),
              ),
            ),
          ),
          categoriesLoaded: (data) {
            final mains = data.mainCategories ?? [];
            final subs = data.subCategories ?? [];
            if (mains.isEmpty) {
              return const SliverToBoxAdapter(child: SizedBox.shrink());
            }
            return SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              sliver: SliverList.separated(
                itemCount: mains.length,
                separatorBuilder: (_, _) => Gap(14.h),
                itemBuilder: (context, index) {
                  final CategoryModel main = mains[index];
                  final children = subs
                      .where((s) => s.parentId == main.id)
                      .toList();
                  return CategoryTile(
                    name:
                        'SHOP ${(main.content ?? main.name ?? '').toUpperCase()}',
                    imageUrl: main.imageUrl,
                    layout: CategoryTileLayout.banner,
                    onTap: () {
                      context.router.push(
                        SubCategoryGridRoute(
                          parent: main,
                          subCategories: children,
                        ),
                      );
                    },
                  );
                },
              ),
            );
          },
          orElse: () => SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40.h),
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
