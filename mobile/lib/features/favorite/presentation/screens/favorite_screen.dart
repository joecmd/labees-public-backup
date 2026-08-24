import 'package:labees/core/widgets/guest_gate.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/features/favorite/presentation/cubits/favorites_cubit.dart';
import 'package:labees/features/favorite/presentation/widgets/favorite_products_list_view.dart';
import 'package:labees/features/favorite/presentation/widgets/followed_brands_list_view.dart';

@RoutePage()
class FavoriteScreen extends StatelessWidget implements AutoRouteWrapper {
  const FavoriteScreen({super.key});
  static const String path = 'favorite';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(create: (_) => getIt<FavoritesCubit>(), child: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: GuestGate(
          message: 'You are not logged in',
          subtitle: 'Sign in to see your favorites.',
          child: RefreshIndicator(
          onRefresh: () async {
            final cubit = context.read<FavoritesCubit>();
            cubit.productsPagingController.refresh();
            cubit.brandsPagingController.refresh();
          },
          child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: LabeesAppBar(
                  title: context.tr(LocaleKeys.favorite_favorites),
                  showBackButton: false,
                ),
              ),
              Gap(40.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                child: Text(
                  context.tr(LocaleKeys.favorite_my_favorites),
                  style: TextStyles.cairo22DarkBlueBold,
                ),
              ),
              Gap(20.h),
              FavoriteProductsListView(
                pagingController: context
                    .read<FavoritesCubit>()
                    .productsPagingController,
              ),
              Gap(20.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                child: Text(
                  context.tr(LocaleKeys.favorite_followed_brands),
                  style: TextStyles.cairo22DarkBlueBold,
                ),
              ),
              Gap(20.h),
              FollowedBrandsListView(
                pagingController: context
                    .read<FavoritesCubit>()
                    .brandsPagingController,
              ),
            ],
          ),
        ),
        ),
        ),
      ),
    );
  }
}
