import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/core/services/fashion_interaction_service.dart';
import 'package:labees/features/brands/presentation/cubits/brands_cubit.dart';
import 'package:labees/features/brands/presentation/widgets/brand_profile_details.dart';
import 'package:labees/features/brands/presentation/widgets/brand_main_categories.dart';

@RoutePage()
class BrandProfileScreen extends StatelessWidget implements AutoRouteWrapper {
  const BrandProfileScreen({super.key, required this.brand});
  static const String path = '/brand-profile';
  final BrandModel brand;

  @override
  Widget wrappedRoute(BuildContext context) {
    unawaited(
      FashionInteractionService.instance.track(
        'brand_view',
        brandId: brand.id,
        sourceSurface: 'brand_profile',
      ),
    );
    return BlocProvider(
      create: (context) => getIt<BrandsCubit>()
        ..getBrandCategories(brand.id!)
        // Resolve the real follow state so the button shows "Following" on
        // load instead of always starting as "Follow" (brand payload has no
        // isFollowing flag).
        ..checkIfFollowing(brand.id!),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              LabeesAppBar(title: context.tr(LocaleKeys.brands_brandProfile)),
              Gap(16.h),
              BrandProfileDetails(brand: brand),
              Gap(16.h),
              Expanded(child: BrandMainCategories(brandId: brand.id ?? '')),
            ],
          ),
        ),
      ),
    );
  }
}
