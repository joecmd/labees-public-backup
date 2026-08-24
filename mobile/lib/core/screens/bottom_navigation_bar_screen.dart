import 'dart:math';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/widgets/push_permission_primer.dart';
import 'package:labees/features/discover/presentation/screens/discover_feed_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/localization/locale_keys.g.dart';

@RoutePage()
class BottomNavigationBarScreen extends StatelessWidget {
  const BottomNavigationBarScreen({super.key});
  static const String path = '/bottom-navigation-bar';
  final verticalPadding = 18;

  @override
  Widget build(BuildContext context) {
    return AutoTabsRouter(
      routes: [
        HomeRoute(),
        FavoriteRoute(),
        ProfileRoute(), // LabeesRoute(),
        BrandsRoute(),
        ProfileRoute(),
      ],
      transitionBuilder: (context, child, animation) => FadeTransition(
        opacity: animation,
        // the passed child is technically our animated selected-tab page
        child: child,
      ),
      builder: (context, child) {
        final tabsRouter = AutoTabsRouter.of(context);
        return Scaffold(
          // Runs the push-permission priming once (Stage 2.3); renders nothing.
          body: Stack(children: [child, const PushPermissionPrimer()]),
          // SafeArea reserves the Android system-nav inset so the fixed-height
          // bar isn't squeezed into an overflow (Stage 2.5 polish).
          bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
              height: 64.h,
              decoration: const BoxDecoration(color: Colors.white),
              child: BottomNavigationBar(
                showSelectedLabels: false,
                showUnselectedLabels: false,
                selectedFontSize: 0, // to remove top and bottom padding
                unselectedFontSize: 0, // to remove top and bottom padding
                elevation: 0,
                backgroundColor: Colors.white,
                selectedItemColor: Colors.black,
                unselectedItemColor: const Color(0xFF8E8E8E),
                type: BottomNavigationBarType.fixed,
                currentIndex: tabsRouter.activeIndex,
                onTap: (index) {
                  if (index == 2) {
                    // Center LB tab opens the full-screen discover scroll feed
                    // (over the tabs; it has its own back arrow).
                    context.router.pushPath(DiscoverFeedScreen.path);
                    return;
                  }
                  tabsRouter.setActiveIndex(index);
                },
                items: [
                  BottomNavigationBarItem(
                    icon: SizedBox(
                      width: 30.w,
                      height: 30.h,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Icon(
                          tabsRouter.activeIndex == 0
                              ? FontAwesomeIcons.solidHouse
                              : FontAwesomeIcons.house,
                        ),
                      ),
                    ),
                    label: context.tr(LocaleKeys.navigation_home),
                  ),
                  BottomNavigationBarItem(
                    icon: SizedBox(
                      width: 30.w,
                      height: 30.h,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Icon(
                          tabsRouter.activeIndex == 1
                              ? FontAwesomeIcons.solidHeart
                              : FontAwesomeIcons.heart,
                        ),
                      ),
                    ),
                    label: context.tr(LocaleKeys.navigation_favorites),
                  ),
                  BottomNavigationBarItem(
                    icon: Container(
                      decoration: BoxDecoration(
                        color: tabsRouter.activeIndex == 2
                            ? AppColors.mainDarkBlueColor
                            : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      width: 36.w * 2 / sqrt(2),
                      height: 36.h * 2 / sqrt(2),
                      child: Center(
                        child: SizedBox(
                          width: 36.w,
                          height: 36.h,
                          child: FittedBox(
                            fit: BoxFit.contain,
                            child: Image.asset(
                              tabsRouter.activeIndex == 2
                                  ? AppImages.iconWhite
                                  : AppImages.iconNavy,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                    label: context.tr(LocaleKeys.navigation_labees),
                  ),
                  BottomNavigationBarItem(
                    icon: SizedBox(
                      width: 36.w,
                      height: 36.h,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SvgPicture.asset(
                          tabsRouter.activeIndex == 3
                              ? AppImages.brandsIconSolid
                              : AppImages.brandsIcon,
                        ),
                      ),
                    ),
                    label: context.tr(LocaleKeys.navigation_brands),
                  ),
                  BottomNavigationBarItem(
                    icon: SizedBox(
                      width: 30.w,
                      height: 30.h,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Icon(
                          tabsRouter.activeIndex == 4
                              ? FontAwesomeIcons.solidCircleUser
                              : FontAwesomeIcons.circleUser,
                        ),
                      ),
                    ),
                    label: context.tr(LocaleKeys.navigation_profile),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
