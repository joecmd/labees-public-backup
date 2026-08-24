import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/widgets/centered_empty_state.dart';
import 'package:labees/features/brands/presentation/cubits/brands_cubit.dart';
import 'package:labees/features/home/presentation/cubits/home_cubit.dart';
import 'package:labees/features/home/presentation/cubits/home_state.dart';
import 'package:labees/features/home/presentation/widgets/small_brand_widget.dart';

class SearchBrandsList extends StatelessWidget {
  const SearchBrandsList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<BrandsCubit>(),
      child: BlocBuilder<HomeCubit, HomeState>(
        buildWhen: (previous, current) =>
            current is HomeSearchError ||
            current is HomeSearchLoaded ||
            current is HomeSearchLoading,
        builder: (context, state) {
          return state.maybeWhen(
            searchLoading: () => SizedBox(
              height: 370.h,
              child: Center(
                child: CircularProgressIndicator(
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ),
            searchError: (message) => SizedBox.shrink(),
            orElse: () => SizedBox.shrink(),
            searchLoaded: (searchData) {
              final brandsList = searchData.brands ?? [];
              if (brandsList.isEmpty) {
                if ((searchData.products ?? []).isEmpty) {
                  return const SizedBox.shrink();
                }
                return SizedBox(
                  height: 370.h,
                  child: CenteredEmptyState(
                    message: context.tr(LocaleKeys.home_brandsComingSoon),
                    padding: EdgeInsets.symmetric(horizontal: 30.w),
                  ),
                );
              }
              return SizedBox(
                height: 370.h,
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 30.w),
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    return SmallBrandWidget(brand: brandsList[index]);
                  },
                  separatorBuilder: (context, index) => SizedBox(width: 16.w),
                  itemCount: brandsList.length,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
