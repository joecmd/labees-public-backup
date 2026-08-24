import 'package:auto_route/auto_route.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/features/cart/presentation/screens/cart_screen.dart';
import 'package:labees/features/home/presentation/cubits/home_cubit.dart';
import 'package:labees/features/home/presentation/screens/home_search_screen.dart';
import 'package:labees/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:labees/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees/features/profile/presentation/cubits/profile_state.dart';

class HomeWelcomeSection extends StatelessWidget {
  const HomeWelcomeSection({super.key});
  // TODO: update doesn't reflect changes immediately after editing profile

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      buildWhen: (previous, current) =>
          current is GetProfileSuccess || current is UpdateProfileSuccess,
      builder: (context, state) {
        return SizedBox(
          height: 64.h,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            child: Row(
              children: [
                Image.asset(
                  AppImages.wordmarkNavy,
                  width: 104.w,
                  height: 42.h,
                  fit: BoxFit.contain,
                ),
                const Spacer(),
                _HeaderAction(
                  icon: CupertinoIcons.search,
                  onTap: () {
                    HomeCubit.searchController.clear();
                    context.router.pushPath(HomeSearchScreen.path);
                  },
                ),
                Gap(4.w),
                _HeaderAction(
                  icon: CupertinoIcons.bell,
                  onTap: () {
                    context.router.pushPath(NotificationsScreen.path);
                  },
                ),
                Gap(4.w),
                _HeaderAction(
                  icon: CupertinoIcons.bag,
                  onTap: () => context.router.pushPath(CartScreen.path),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 25.r,
      child: SizedBox.square(
        dimension: 44.r,
        child: Icon(icon, size: 27.sp, color: AppColors.blackColor),
      ),
    );
  }
}
