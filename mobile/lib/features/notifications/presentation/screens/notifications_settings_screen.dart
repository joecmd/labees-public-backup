import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/widgets/app_setting_tile.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';

@RoutePage()
class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});
  static const String path = '/notifications-settings';

  @override
  State<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends State<NotificationsSettingsScreen> {
  bool _generalNotification = true;
  bool _orderUpdates = true;
  // bool _promotionsOffers = true;
  bool _newProductAlerts = false;
  bool _deliveryUpdates = true;
  // bool _feedbackRequests = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LabeesAppBar(title: context.tr(LocaleKeys.notifications_settings_title)),
              AppSettingTile(
                icon: CupertinoIcons.bell,
                title: context.tr(LocaleKeys.notifications_general),
                showToggle: true,
                isToggled: _generalNotification,
                onToggleChanged: (value) =>
                    setState(() => _generalNotification = value),
              ),
              Gap(4.h),
              Divider(color: AppColors.offWhiteColor, thickness: 1),
              Gap(4.h),
              Expanded(
                child: ListView(
                  children: [
                    AppSettingTile(
                      icon: Icons.shopping_bag_outlined,
                      title: context.tr(LocaleKeys.notifications_order_updates_title),
                      subtitle: context.tr(LocaleKeys.notifications_order_updates_desc),
                      showToggle: true,
                      isToggled: _orderUpdates,
                      onToggleChanged: (value) =>
                          setState(() => _orderUpdates = value),
                    ),
                    // AppSettingTile(
                    //   icon: Icons.local_offer_outlined,
                    //   title: "Promotions & Offers",
                    //   subtitle:
                    //       "Receive alerts about deals, discounts, and exclusive offers",
                    //   showToggle: true,
                    //   isToggled: _promotionsOffers,
                    //   onToggleChanged: (value) =>
                    //       setState(() => _promotionsOffers = value),
                    // ),
                    AppSettingTile(
                      icon: Icons.new_releases_outlined,
                      title: context.tr(LocaleKeys.notifications_new_product_title),
                      subtitle: context.tr(LocaleKeys.notifications_new_product_desc),
                      showToggle: true,
                      isToggled: _newProductAlerts,
                      onToggleChanged: (value) =>
                          setState(() => _newProductAlerts = value),
                    ),
                    AppSettingTile(
                      icon: Icons.local_shipping_outlined,
                      title: context.tr(LocaleKeys.notifications_delivery_updates_title),
                      subtitle: context.tr(LocaleKeys.notifications_delivery_updates_desc),
                      showToggle: true,
                      isToggled: _deliveryUpdates,
                      onToggleChanged: (value) =>
                          setState(() => _deliveryUpdates = value),
                    ),
                    // AppSettingTile(
                    //   icon: Icons.feedback_outlined,
                    //   title: "Feedback Requests",
                    //   subtitle:
                    //       "Share your experience and review recent orders",
                    //   showToggle: true,
                    //   isToggled: _feedbackRequests,
                    //   onToggleChanged: (value) =>
                    //       setState(() => _feedbackRequests = value),
                    // ),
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
