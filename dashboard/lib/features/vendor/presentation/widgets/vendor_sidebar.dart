import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/helpers/shared_pref_helper.dart';
import 'package:labees_dashboard/core/widgets/sidebar_header.dart';
import 'package:labees_dashboard/core/widgets/sidebar_nav_item.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/login_screen.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_state.dart';
import 'package:labees_dashboard/features/returns/presentation/screens/vendor_returns_screen.dart';
import 'package:labees_dashboard/features/reviews/presentation/screens/products_reviews_screen.dart';
import 'package:labees_dashboard/features/store/presentation/screens/edit_store_profile_screen.dart';
import 'package:labees_dashboard/features/store/presentation/screens/payment_information_screen.dart';
import 'package:labees_dashboard/features/vendor/presentation/screens/vendor_dashboard_screen.dart';
import 'package:labees_dashboard/features/vendor/presentation/screens/vendor_learning_center_screen.dart';
import 'package:labees_dashboard/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:labees_dashboard/features/products/presentation/screens/manage_products_screen.dart';
import 'package:labees_dashboard/features/coupons/presentation/screens/coupons_list_screen.dart';
import 'package:labees_dashboard/features/labels/presentation/screens/labels_screen.dart';
import 'package:labees_dashboard/features/orders/presentation/screens/vendor_orders_screen.dart';
import 'package:labees_dashboard/features/store/presentation/screens/store_profile_screen.dart';

/// Shared sidebar navigation widget for all vendor dashboard screens.
class VendorSidebar extends StatelessWidget {
  /// The route path of the currently active screen, used to highlight the
  /// active nav item.
  final String activeRoute;

  const VendorSidebar({super.key, required this.activeRoute});

  static const List<SidebarItem> items = [
    SidebarItem(
      icon: FontAwesomeIcons.tableColumns,
      label: 'Dashboard',
      routePath: VendorDashboardScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.boxOpen,
      label: 'Orders',
      routePath: VendorOrdersScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.tag,
      label: 'Products',
      routePath: ManageProductsScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.star,
      label: 'Products Reviews',
      routePath: ProductsReviewsScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.percent,
      label: 'Coupons & Discounts',
      routePath: CouponsListScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.arrowRightArrowLeft,
      label: 'Process Returns',
      routePath: VendorReturnsScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.graduationCap,
      label: 'Learning Center',
      routePath: VendorLearningCenterScreen.routePath,
    ),
    SidebarItem(
      icon: FontAwesomeIcons.store,
      label: 'Store Settings',
      routePath: StoreProfileScreen.routePath,
      hasSubItems: true,
    ),
  ];

  static const List<({String label, String? routePath})> storeSubItems = [
    (label: 'Manage Store', routePath: EditStoreProfileScreen.routePath),
    (
      label: 'Payout Information',
      routePath: PaymentInformationScreen.routePath,
    ),
    (label: 'Product Labels', routePath: LabelsScreen.routePath),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 255.w,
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
          // Header
          const SidebarHeader(),

          // User profile
          InkWell(
            mouseCursor: SystemMouseCursors.click,
            onTap: () => context.go(EditProfileScreen.routePath),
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
                            orElse: () => 'Vendor',
                          ),
                          style: TextStyles.cairo16DarkBlueMedium,
                        ),
                      ),
                      Text(
                        'Seller Profile',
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

          SizedBox(height: 10.h),

          // Nav items
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  ...items.map((item) {
                    final isStoreSettings = item.hasSubItems;
                    final isActive = isStoreSettings
                        ? (activeRoute == EditStoreProfileScreen.routePath ||
                              activeRoute ==
                                  PaymentInformationScreen.routePath ||
                              activeRoute == StoreProfileScreen.routePath ||
                              activeRoute == LabelsScreen.routePath)
                        : activeRoute == item.routePath;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SidebarNavItem(
                          icon: item.icon,
                          label: item.label,
                          isActive: isActive,
                          onTap: () => context.go(
                            isStoreSettings
                                ? StoreProfileScreen.routePath
                                : item.routePath,
                          ),
                        ),
                        if (isStoreSettings && isActive) ...[
                          ...storeSubItems.map(
                            (sub) => Padding(
                              padding: EdgeInsetsDirectional.only(
                                start: 24.w,
                                bottom: 4.h,
                              ),
                              child: InkWell(
                                mouseCursor: sub.routePath == null
                                    ? SystemMouseCursors.basic
                                    : SystemMouseCursors.click,
                                borderRadius: BorderRadius.circular(6.r),
                                onTap: sub.routePath == null
                                    ? null
                                    : () => context.go(sub.routePath!),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8.w,
                                    vertical: 8.h,
                                  ),
                                  child: Text(
                                    sub.label,
                                    style: TextStyle(
                                      fontFamily: FontFamilyHelper.cairo,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeightHelper.medium,
                                      color: AppColors.greyBlueColor.withValues(
                                        alpha: sub.routePath != null
                                            ? 1.0
                                            : 0.6,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),

          // Divider
          Divider(
            color: AppColors.greyBlueColor.withValues(alpha: 0.3),
            thickness: 0.5,
            indent: 14.w,
            endIndent: 14.w,
          ),

          // Logout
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
                  SizedBox(width: 8.w),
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
