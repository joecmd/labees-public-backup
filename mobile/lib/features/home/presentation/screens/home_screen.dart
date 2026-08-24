import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/features/home/presentation/cubits/home_cubit.dart';
import 'package:labees/features/home/presentation/cubits/curated_home_cubit.dart';
import 'package:labees/features/home/presentation/widgets/curated_home_sections.dart';
import 'package:labees/features/home/presentation/widgets/home_banner_section.dart';
import 'package:labees/features/home/presentation/widgets/home_categories_section.dart';
import 'package:labees/features/home/presentation/widgets/home_campaigns_section.dart';
import 'package:labees/features/home/presentation/widgets/home_welcome_section.dart';
import 'package:labees/features/home/presentation/widgets/lists/explore_products_grid.dart';
import 'package:labees/features/profile/presentation/cubits/profile_cubit.dart';

@RoutePage()
class HomeScreen extends StatelessWidget implements AutoRouteWrapper {
  const HomeScreen({super.key});
  static const String path = 'home';

  @override
  Widget wrappedRoute(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<HomeCubit>()..loadInitialData()),
        BlocProvider(create: (_) => getIt<CuratedHomeCubit>()..loadSections()),
      ],
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            final cubit = context.read<HomeCubit>();
            await Future.wait([
              cubit.loadInitialData(),
              context.read<CuratedHomeCubit>().loadSections(),
            ]);
            cubit.exploreProductsPagingController.refresh();
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    BlocProvider(
                      create: (context) =>
                          getIt<ProfileCubit>()..getUserProfile(),
                      child: HomeWelcomeSection(),
                    ),
                    HomeBannerSection(),
                    Padding(
                      padding: EdgeInsets.fromLTRB(34.w, 32.h, 34.w, 28.h),
                      child: Text(
                        'Qatar’s local brands, curated by Labees.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black,
                          fontFamily: 'Cairo',
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w300,
                          height: 1.55,
                        ),
                      ),
                    ),
                    HomeCategoriesSection(),
                    Gap(38.h),
                    HomeCampaignsSection(),
                    Gap(38.h),
                    CuratedHomeSections(),
                    Gap(18.h),
                  ],
                ),
              ),
              ExploreProductsGrid(),
            ],
          ),
        ),
      ),
    );
  }
}
