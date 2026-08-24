import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/routing/app_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/sidebar_header.dart';
import 'package:labees_dashboard/core/widgets/sidebar_nav_item.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/helpers/shared_pref_helper.dart';
import 'package:labees_dashboard/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:labees_dashboard/features/admin/presentation/screens/storefront_studio_screen.dart';
import 'package:labees_dashboard/features/categories/presentation/screens/categories_management_screen.dart';
import 'package:labees_dashboard/features/banners/presentation/screens/banners_management_screen.dart';
import 'package:labees_dashboard/features/home_sections/presentation/screens/home_sections_management_screen.dart';
import 'package:labees_dashboard/features/notifications/presentation/screens/push_composer_screen.dart';
import 'package:labees_dashboard/features/orders/presentation/screens/admin_orders_management_screen.dart';
import 'package:labees_dashboard/features/users/presentation/screens/users_management_screen.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/login_screen.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_state.dart';
import 'package:labees_dashboard/features/support/presentation/screens/support_inbox_screen.dart';
import 'package:labees_dashboard/features/settlements/presentation/screens/settlements_screen.dart';
import 'package:labees_dashboard/features/settings/presentation/screens/admin_system_settings_screen.dart';
import 'package:labees_dashboard/features/vendor_invitations/presentation/vendor_invitations_screen.dart';

/// Shared sidebar navigation widget for all admin dashboard screens.
class AdminSidebar extends StatelessWidget {
  /// The route path of the currently active screen.
  final String activeRoute;

  const AdminSidebar({super.key, required this.activeRoute});

  static const List<SidebarItem> items = [
    SidebarItem(
      icon: FontAwesomeIcons.tableColumns,
      label: 'Dashboard',
      routePath: AdminDashboardScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.users,
      label: 'Users',
      routePath: UsersManagementScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.userPlus,
      label: 'Vendor Invitations',
      routePath: VendorInvitationsScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.boxOpen,
      label: 'Orders',
      routePath: AdminOrdersManagementScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.arrowRightArrowLeft,
      label: 'Process Returns',
      routePath: adminReturnsPath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.layerGroup,
      label: 'Categories',
      routePath: CategoriesManagementScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.wandMagicSparkles,
      label: 'Storefront Studio',
      routePath: StorefrontStudioScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.bell,
      label: 'Push Notifications',
      routePath: PushComposerScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.headset,
      label: 'Support Inbox',
      routePath: SupportInboxScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.moneyCheckDollar,
      label: 'Settlements',
      routePath: SettlementsScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.gear,
      label: 'System Settings',
      routePath: AdminSystemSettingsScreen.routePath,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 261.w,
      height: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.sidebarBg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 4,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────
          const SidebarHeader(),

          // ── User profile ─────────────────────────────────────
          InkWell(
            mouseCursor: SystemMouseCursors.click,
            onTap: () => context.go(adminEditProfilePath),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 15.h),
              child: Row(
                children: [
                  BlocBuilder<ProfileCubit, ProfileState>(
                    buildWhen: (_, c) =>
                        c is ProfileFetchLoading ||
                        c is ProfileFetchSuccess ||
                        c is ProfileFetchError,
                    builder: (context, state) {
                      final avatarUrl = state.maybeWhen(
                        profileSuccess: (profile) => profile.avatarUrl,
                        orElse: () => null,
                      );
                      final hasAvatar =
                          avatarUrl != null && avatarUrl.isNotEmpty;
                      return CircleAvatar(
                        radius: 20.r,
                        backgroundColor: AppColors.greyBlueColor,
                        backgroundImage: hasAvatar
                            ? CachedNetworkImageProvider(avatarUrl)
                            : null,
                        child: hasAvatar
                            ? null
                            : Icon(
                                FontAwesomeIcons.user,
                                size: 18.sp,
                                color: AppColors.whiteColor,
                              ),
                      );
                    },
                  ),
                  Gap(8.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BlocBuilder<ProfileCubit, ProfileState>(
                        buildWhen: (_, c) =>
                            c is ProfileFetchLoading ||
                            c is ProfileFetchSuccess ||
                            c is ProfileFetchError,
                        builder: (context, state) => Text(
                          state.maybeWhen(
                            profileSuccess: (profile) => profile.fullName,
                            orElse: () => 'Admin',
                          ),
                          style: TextStyle(
                            fontFamily: FontFamilyHelper.cairo,
                            fontSize: 16.sp,
                            fontWeight: FontWeightHelper.medium,
                            color: AppColors.mainDarkBlueColor,
                          ),
                        ),
                      ),
                      Text(
                        'Admin Profile',
                        style: TextStyle(
                          fontFamily: FontFamilyHelper.cairo,
                          fontSize: 8.sp,
                          fontWeight: FontWeightHelper.medium,
                          color: AppColors.mainDarkBlueColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Gap(10.h),

          // ── Nav items ────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final isActive =
                      activeRoute == item.routePath ||
                      (item.routePath == StorefrontStudioScreen.routePath &&
                          (activeRoute == BannersManagementScreen.routePath ||
                              activeRoute ==
                                  HomeSectionsManagementScreen.routePath)) ||
                      (item.routePath ==
                              AdminOrdersManagementScreen.routePath &&
                          activeRoute.startsWith(
                            AdminOrdersManagementScreen.routePath,
                          ));
                  return SidebarNavItem(
                    icon: item.icon,
                    label: item.label,
                    isActive: isActive,
                    enabled: item.enabled,
                    onTap: () => context.go(item.routePath),
                  );
                },
              ),
            ),
          ),

          // ── Divider ──────────────────────────────────────────
          Divider(
            color: AppColors.greyBlueColor.withValues(alpha: 0.3),
            thickness: 0.5,
            indent: 14.w,
            endIndent: 14.w,
          ),

          // ── Logout ───────────────────────────────────────────
          Padding(
            padding: EdgeInsets.only(left: 14.w, bottom: 24.h, top: 8.h),
            child: InkWell(
              mouseCursor: SystemMouseCursors.click,
              onTap: () async {
                await SharedPrefHelper.removeData(SharedPrefKeys.userToken);
                if (context.mounted) context.go(LoginScreen.routePath);
              },
              child: Row(
                children: [
                  Icon(
                    FontAwesomeIcons.rightFromBracket,
                    size: 18.sp,
                    color: AppColors.redColor,
                  ),
                  Gap(8.w),
                  Text(
                    'Logout',
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 14.sp,
                      fontWeight: FontWeightHelper.bold,
                      color: AppColors.redColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
