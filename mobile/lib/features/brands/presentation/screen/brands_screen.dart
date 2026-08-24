import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/brands/presentation/cubits/brands_cubit.dart';
import 'package:labees/features/brands/presentation/cubits/brands_state.dart';
import 'package:labees/features/brands/presentation/widgets/brand_and_products.dart';

@RoutePage()
class BrandsScreen extends StatelessWidget implements AutoRouteWrapper {
  const BrandsScreen({super.key});
  static const String path = 'brands';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<BrandsCubit>()..getAllBrands(),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            context.read<BrandsCubit>().getAllBrands();
            // Give the reload a moment so the spinner doesn't vanish instantly.
            await Future<void>.delayed(const Duration(milliseconds: 600));
          },
          child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Gap(20.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icon(Icons.search, size: 24.sp, color: Colors.transparent),
                    Text(
                      context.tr(LocaleKeys.brands_brands),
                      style: TextStyles.cairo18DarkBlueBold,
                    ),
                    // Icon(
                    //   Icons.search,
                    //   size: 24.sp,
                    //   color: AppColors.mainDarkBlueColor,
                    // ),
                  ],
                ),
              ),
              // Gap(40.h),
              // Padding(
              //   padding: EdgeInsets.symmetric(horizontal: 14.w),
              //   child: Text(
              //     "Your Favorite Brands",
              //     style: TextStyles.cairo22DarkBlueBold,
              //   ),
              // ),
              // Gap(20.h),
              // const FavoriteBrandListView(),
              Gap(40.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                child: Text(
                  context.tr(LocaleKeys.brands_recommendedForYou),
                  style: TextStyles.cairo22DarkBlueBold,
                ),
              ),
              Gap(20.h),
              BlocBuilder<BrandsCubit, BrandsState>(
                buildWhen: (previous, current) =>
                    current is BrandsSuccess ||
                    current is BrandsError ||
                    current is BrandsLoading,
                builder: (context, state) {
                  return state.maybeWhen(
                    brandsLoading: () {
                      return SizedBox(
                        height: 500.h,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.mainDarkBlueColor,
                          ),
                        ),
                      );
                    },
                    brandsSuccess: (data) {
                      final brands = data.data?.brands ?? const <BrandModel>[];
                      final recommended = brands.take(2).toList();
                      if (recommended.isEmpty) return const SizedBox.shrink();
                      return Column(
                        children: [
                          for (final brand in recommended) ...[
                            BrandAndProducts(brand: brand),
                            if (brand != recommended.last) Gap(40.h),
                          ],
                        ],
                      );
                    },
                    brandsError: (message) {
                      return SizedBox.shrink();
                    },
                    orElse: () {
                      return SizedBox.shrink();
                    },
                  );
                },
              ),
              Gap(40.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                child: Text(
                  context.tr(LocaleKeys.brands_newArrivals),
                  style: TextStyles.cairo22DarkBlueBold,
                ),
              ),
              Gap(20.h),
              BlocBuilder<BrandsCubit, BrandsState>(
                buildWhen: (previous, current) =>
                    current is BrandsSuccess ||
                    current is BrandsError ||
                    current is BrandsLoading,
                builder: (context, state) {
                  return state.maybeWhen(
                    brandsLoading: () {
                      return SizedBox(
                        height: 500.h,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.mainDarkBlueColor,
                          ),
                        ),
                      );
                    },
                    brandsSuccess: (data) {
                      final brands = data.data?.brands ?? const <BrandModel>[];
                      final newArrivals = brands.take(2).toList();
                      if (newArrivals.isEmpty) return const SizedBox.shrink();
                      return Column(
                        children: [
                          for (final brand in newArrivals) ...[
                            BrandAndProducts(brand: brand),
                            if (brand != newArrivals.last) Gap(40.h),
                          ],
                        ],
                      );
                    },
                    brandsError: (message) {
                      return SizedBox.shrink();
                    },
                    orElse: () {
                      return SizedBox.shrink();
                    },
                  );
                },
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
