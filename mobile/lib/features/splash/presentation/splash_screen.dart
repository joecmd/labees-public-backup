import 'package:auto_route/auto_route.dart';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/helpers/extensions.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/screens/bottom_navigation_bar_screen.dart';
import 'package:labees/core/themes/app_colors.dart';

@RoutePage()
class SplashScreen extends StatefulWidget {
  static const String path = '/splash';
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool isLoggedIn = false;
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Animation<double> _pillFade;

  @override
  void initState() {
    super.initState();
    _checkIfLoggedInUser();

    // Clean intro: the logo fades + gently scales in over the first ~55% of
    // the timeline, then the "Made in Qatar" pill fades in after it settles.
    // No bounce/shake. A slightly longer hold gives the "waiting screen" feel.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeIn),
    );
    _scale = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
      ),
    );
    _pillFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
    );
    _controller.forward();

    // Hold briefly, then enter the app (guest-first — everyone lands on the app).
    final router = context.router;
    Future.delayed(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      router.replacePath(BottomNavigationBarScreen.path);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: Stack(
        children: [
          // Logo: fades + gently scales into the centre of the screen.
          Center(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Hero(
                  tag: kLogoTag,
                  child: Image.asset(
                    AppImages.wordmarkNavy,
                    width: 220.w,
                    height: 150.h,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
          // "Made in Qatar with love" pill, pinned to the bottom-left ABOVE the
          // phone's system nav bar (SafeArea) so its position/size is consistent
          // across devices. Fades in slightly after the logo settles.
          SafeArea(
            minimum: EdgeInsets.only(bottom: 54.h),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: FadeTransition(
                  opacity: _pillFade,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 13.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.offWhiteColor,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          AppImages.iconNavy,
                          width: 27.w,
                          height: 27.h,
                          fit: BoxFit.contain,
                        ),
                        Gap(10.w),
                        Text(
                          'Made in Qatar with ',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.greyColor,
                          ),
                        ),
                        Icon(
                          Icons.favorite,
                          size: 18.sp,
                          color: AppColors.redColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _checkIfLoggedInUser() async {
    String? userToken = await SharedPrefHelper.getSecuredString(
      SharedPrefKeys.userToken,
    );
    if (!userToken.isNullOrEmpty()) {
      isLoggedIn = true;
      await SharedPrefHelper.loadUser();
    } else {
      isLoggedIn = false;
    }
  }
}
