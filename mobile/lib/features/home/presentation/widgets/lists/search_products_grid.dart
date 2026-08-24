import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/widgets/centered_empty_state.dart';
import 'package:labees/features/home/presentation/cubits/home_cubit.dart';
import 'package:labees/features/home/presentation/cubits/home_state.dart';
import 'package:labees/features/home/presentation/widgets/product_widget.dart';
import 'package:labees/features/product/presentation/cubits/product_cubit.dart';

class SearchProductsGrid extends StatelessWidget {
  const SearchProductsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ProductCubit>(),
      child: BlocBuilder<HomeCubit, HomeState>(
        buildWhen: (previous, current) =>
            current is HomeSearchError ||
            current is HomeSearchLoaded ||
            current is HomeSearchLoading,
        builder: (context, state) {
          return state.maybeWhen(
            searchLoading: () => SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 30.w),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: CircularProgressIndicator(
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ),
            searchError: (message) =>
                SliverToBoxAdapter(child: SizedBox.shrink()),
            orElse: () => SliverToBoxAdapter(child: SizedBox.shrink()),
            searchLoaded: (searchData) {
              final productsList = searchData.products ?? [];
              if (productsList.isEmpty) {
                return SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 30.w),
                  sliver: SliverToBoxAdapter(
                    child: CenteredEmptyState(
                      message: context.tr(LocaleKeys.home_brandsComingSoon),
                      padding: EdgeInsets.symmetric(vertical: 48.h),
                    ),
                  ),
                );
              }
              return SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 30.w),
                sliver: SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12.h,
                    crossAxisSpacing: 24.w,
                    childAspectRatio: 0.54,
                  ),
                  itemCount: productsList.length,
                  itemBuilder: (context, index) {
                    final item = productsList[index];
                    return ProductWidget(product: item.toEntity());
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
