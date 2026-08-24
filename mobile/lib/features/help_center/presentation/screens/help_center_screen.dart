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
import 'package:labees/features/help_center/presentation/screens/contact_support_screen.dart';
import 'package:labees/features/help_center/presentation/screens/faq_screen.dart';
import 'package:labees/features/help_center/presentation/screens/order_issues_screen.dart';
import 'package:labees/features/help_center/presentation/screens/support_tickets_screen.dart';

@RoutePage()
class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});
  static const String path = '/help-center';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LabeesAppBar(title: context.tr(LocaleKeys.help_center_title)),
              // AppTextFormField(
              //   hintText: "Search for help",
              //   preffixIcon: Icons.search,
              //   fillColor: AppColors.offWhiteColor,
              //   borderRadius: 12,
              //   enabledBorder: OutlineInputBorder(
              //     borderRadius: BorderRadius.circular(12),
              //     borderSide: BorderSide.none,
              //   ),
              //   focusedBorder: OutlineInputBorder(
              //     borderRadius: BorderRadius.circular(12),
              //     borderSide: BorderSide.none,
              //   ),
              //   validator: (_) => null,
              // ),
              // Gap(20.h),
              Text(
                context.tr(LocaleKeys.help_center_common_questions),
                style: TextStyles.cairo20DarkBlueBold,
              ),
              Gap(8.h),
              Expanded(
                child: ListView(
                  children: [
                    AppSettingTile(
                      icon: Icons.help_outline_rounded,
                      title: context.tr(LocaleKeys.help_center_faq_title),
                      subtitle: context.tr(LocaleKeys.help_center_faq_subtitle),
                      onTap: () => context.router.pushPath(FaqScreen.path),
                      trailingWidget: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16.sp,
                        color: AppColors.greyBlueColor,
                      ),
                    ),
                    AppSettingTile(
                      icon: Icons.forum_outlined,
                      title: context.tr(
                        LocaleKeys.help_center_support_requests,
                      ),
                      subtitle: context.tr(
                        LocaleKeys.help_center_support_requests_subtitle,
                      ),
                      onTap: () =>
                          context.router.pushPath(SupportTicketsScreen.path),
                      trailingWidget: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16.sp,
                        color: AppColors.greyBlueColor,
                      ),
                    ),
                    AppSettingTile(
                      icon: Icons.support_agent_rounded,
                      title: context.tr(
                        LocaleKeys.help_center_contact_support_title,
                      ),
                      subtitle: context.tr(
                        LocaleKeys.help_center_contact_support_subtitle,
                      ),
                      onTap: () =>
                          context.router.pushPath(ContactSupportScreen.path),
                      trailingWidget: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16.sp,
                        color: AppColors.greyBlueColor,
                      ),
                    ),
                    AppSettingTile(
                      icon: CupertinoIcons.cube_box,
                      title: context.tr(
                        LocaleKeys.help_center_order_issues_title,
                      ),
                      subtitle: context.tr(
                        LocaleKeys.help_center_order_issues_subtitle,
                      ),
                      onTap: () =>
                          context.router.pushPath(OrderIssuesScreen.path),
                      trailingWidget: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16.sp,
                        color: AppColors.greyBlueColor,
                      ),
                    ),
                    // AppSettingTile(
                    //   icon: Icons.payment_outlined,
                    //   title: "Payments & Refunds",
                    //   subtitle: "Information about payments and refunds",
                    //   onTap: () {},
                    //   trailingWidget: Icon(
                    //     Icons.arrow_forward_ios_rounded,
                    //     size: 16.sp,
                    //     color: AppColors.greyBlueColor,
                    //   ),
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
