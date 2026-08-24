import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/core/services/fashion_interaction_service.dart';
import 'package:labees/features/home/presentation/cubits/home_cubit.dart';
import 'package:labees/features/home/presentation/widgets/lists/explore_products_grid.dart';
import 'package:labees/features/home/presentation/widgets/lists/search_products_grid.dart';

/// Product listing for a tapped category tile.
///
/// Two modes:
///  - [searchQuery] set (used by the hardcoded Pronto taxonomy) → runs the
///    product search endpoint and renders [SearchProductsGrid].
///  - otherwise → filters by backend category ids via `selectCategory` and
///    renders the paginated [ExploreProductsGrid].
@RoutePage()
class CategoryProductsScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const CategoryProductsScreen({
    super.key,
    required this.title,
    this.searchQuery,
    this.parentCategoryId,
    this.subCategoryId,
  });

  static const String path = '/category-products';

  final String title;
  final String? searchQuery;
  final String? parentCategoryId;
  final String? subCategoryId;

  bool get _isSearchMode => searchQuery != null && searchQuery!.isNotEmpty;

  @override
  Widget wrappedRoute(BuildContext context) {
    unawaited(
      FashionInteractionService.instance.track(
        'category_view',
        categoryId: subCategoryId ?? parentCategoryId,
        query: _isSearchMode ? searchQuery : null,
        sourceSurface: 'category_products',
      ),
    );
    return BlocProvider(
      create: (_) {
        final cubit = getIt<HomeCubit>();
        cubit.onlyDiscounted = title.trim().toUpperCase() == 'ON SALE';
        if (_isSearchMode) {
          cubit.search(searchQuery!);
        } else {
          cubit.selectCategory(
            const [],
            parentCategoryId: parentCategoryId,
            subCategoryId: subCategoryId,
          );
        }
        return cubit;
      },
      child: this,
    );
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
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: LabeesAppBar(title: title),
                  ),
                  Gap(10.h),
                ],
              ),
            ),
            if (_isSearchMode)
              const SearchProductsGrid()
            else
              const ExploreProductsGrid(),
          ],
        ),
      ),
    );
  }
}
