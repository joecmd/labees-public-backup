import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_setting_tile.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/features/help_center/presentation/screens/cancel_order_screen.dart';
import 'package:labees/features/help_center/presentation/screens/damaged_item_screen.dart';
import 'package:labees/features/help_center/presentation/screens/item_missing_screen.dart';
import 'package:labees/features/help_center/presentation/screens/order_late_screen.dart';
import 'package:labees/features/help_center/presentation/screens/wrong_item_received_screen.dart';
import 'package:labees/features/orders/presentation/screens/my_orders_screen.dart';

@RoutePage()
class OrderIssuesScreen extends StatelessWidget {
  const OrderIssuesScreen({super.key});
  static const String path = '/order-issues';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LabeesAppBar(title: context.tr(LocaleKeys.help_center_order_issues_title)),
              Text(
                context.tr(LocaleKeys.help_center_order_issues_header),
                style: TextStyles.cairo18DarkBlueBold,
              ),
              Gap(16.h),
              Expanded(
                child: ListView(
                  children: [
                    AppSettingTile(
                      icon: CupertinoIcons.cube_box,
                      title: context.tr(LocaleKeys.help_center_track_orders),
                      subtitle: context.tr(LocaleKeys.help_center_track_orders_desc),
                      onTap: () {
                        context.router.pushPath(MyOrdersScreen.path);
                      },
                    ),
                    AppSettingTile(
                      icon: Icons.remove_circle_outline_rounded,
                      title: context.tr(LocaleKeys.help_center_item_missing_title),
                      subtitle: context.tr(LocaleKeys.help_center_item_missing_desc),
                      onTap: () => context.router.pushPath(ItemMissingScreen.path),
                    ),
                    AppSettingTile(
                      icon: Icons.swap_horiz_rounded,
                      title: context.tr(LocaleKeys.help_center_wrong_item_title),
                      subtitle: context.tr(LocaleKeys.help_center_wrong_item_desc),
                      onTap: () => context.router.pushPath(WrongItemReceivedScreen.path),
                      trailingWidget: Icon(
                        Icons.camera_alt_outlined,
                        size: 24.sp,
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                    AppSettingTile(
                      icon: Icons.cancel_outlined,
                      title: context.tr(LocaleKeys.help_center_cancel_order_title),
                      subtitle: context.tr(LocaleKeys.help_center_cancel_order_desc),
                      onTap: () => context.router.pushPath(CancelOrderScreen.path),
                    ),
                    AppSettingTile(
                      icon: Icons.access_time_outlined,
                      title: context.tr(LocaleKeys.help_center_order_late_title),
                      subtitle: context.tr(LocaleKeys.help_center_order_late_desc),
                      onTap: () => context.router.pushPath(OrderLateScreen.path),
                    ),
                    AppSettingTile(
                      icon: Icons.image_not_supported_outlined,
                      title: context.tr(LocaleKeys.help_center_damaged_item_title),
                      subtitle: context.tr(LocaleKeys.help_center_damaged_item_desc),
                      onTap: () => context.router.pushPath(DamagedItemScreen.path),
                      trailingWidget: Icon(
                        Icons.camera_alt_outlined,
                        size: 24.sp,
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                    Gap(16.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
