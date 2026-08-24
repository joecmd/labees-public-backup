import 'dart:math';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/themes/styles.dart';

class LabeesAppBar extends StatelessWidget {
  const LabeesAppBar({
    super.key,
    this.title,
    this.showBackButton = true,
    this.actions,
  });
  final String? title;
  final bool showBackButton;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Row(
        children: [
          if (showBackButton == true)
            GestureDetector(
              onTap: () {
                context.router.pop();
              },
              child: Stack(
                children: [
                  // TODO: fix the shadow
                  // Positioned(
                  //   bottom: 0,
                  //   child: Transform.rotate(
                  //     angle: 30 * pi / 180, // in radians, e.g. -0.3 rad ≈ -17°
                  //     child: Container(
                  //       width: 100.w,
                  //       height: 2, // thin line
                  //       decoration: BoxDecoration(
                  //         color: Colors.transparent,
                  //         boxShadow: [
                  //           BoxShadow(
                  //             color: Colors.black.withOpacity(0.25),
                  //             blurRadius: 4,
                  //             offset: Offset(0, 4),
                  //           ),
                  //         ],
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  Transform.rotate(
                    angle:
                        (Directionality.of(context) == TextDirection.rtl
                            ? 180
                            : 0) *
                        pi /
                        180, // in radians,
                    child: SvgPicture.asset(AppImages.backArrow, width: 30.w),
                  ),
                ],
              ),
            ), // the svg is in top of the widget
          if (actions != null)
            Visibility(visible: false, child: Row(children: actions!)),
          if (title != null)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                child: Text(
                  title!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyles.cairo18DarkBlueBold,
                ),
              ),
            )
          else
            Spacer(),
          if (actions != null) ...actions!,
          if (showBackButton == true) SizedBox(width: 30.w),
        ],
      ),
    );
  }
}
