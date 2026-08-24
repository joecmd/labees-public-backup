import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/features/banners/presentation/screens/banners_management_screen.dart';
import 'package:labees_dashboard/features/home_sections/presentation/screens/home_sections_management_screen.dart';

/// A plain-language starting point for every customer-homepage change.
///
/// The specialist editors remain separate because they own different API
/// records, but admins no longer need to understand that distinction before
/// they can find the correct control.
class StorefrontStudioScreen extends StatelessWidget {
  const StorefrontStudioScreen({super.key});

  static const String routePath = '/admin/storefront-studio';

  static const List<_StorefrontArea> _areas = [
    _StorefrontArea(
      number: 1,
      title: 'Hero & sale',
      detail: 'Top homepage video/image and the optional sale strip.',
      control: _StudioControl.media,
    ),
    _StorefrontArea(
      number: 2,
      title: 'Brand story',
      detail: 'Editorial story images and supporting photography.',
      control: _StudioControl.media,
    ),
    _StorefrontArea(
      number: 3,
      title: 'Latest Drops',
      detail: 'Edit feature media here; choose its product row separately.',
      control: _StudioControl.both,
    ),
    _StorefrontArea(
      number: 4,
      title: 'Shop This Look',
      detail: 'Left image/video is Media. The two right cards are Products.',
      control: _StudioControl.both,
    ),
    _StorefrontArea(
      number: 5,
      title: 'Shop by Collection',
      detail: 'Women, Men and Kids tabs with three images in each tab.',
      control: _StudioControl.media,
    ),
    _StorefrontArea(
      number: 6,
      title: 'Product & brand rows',
      detail: 'Popular Brands, Hot Picks, Available Now and curated products.',
      control: _StudioControl.products,
    ),
    _StorefrontArea(
      number: 7,
      title: 'Campaigns & editorial',
      detail: 'Campaign, dress, lookbook, review and story media.',
      control: _StudioControl.media,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: ListView(
        padding: EdgeInsets.fromLTRB(28.w, 24.h, 28.w, 32.h),
        children: [
          Text('Storefront Studio', style: TextStyles.cairo22DarkBlueBold),
          SizedBox(height: 4.h),
          Text(
            'Start here whenever you want to change what customers see on the website or app home page.',
            style: TextStyles.cairo14greyBlueRegular,
          ),
          SizedBox(height: 22.h),
          LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 820;
              final cards = [
                _EditorCard(
                  icon: Icons.perm_media_outlined,
                  title: 'Images, video, text & links',
                  description:
                      'Use Storefront & App Media for the visual on the page, its text and where it opens.',
                  buttonLabel: 'Open Media editor',
                  onPressed: () =>
                      context.go(BannersManagementScreen.routePath),
                ),
                _EditorCard(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Products & brands',
                  description:
                      'Use Homepage Products & Brands to choose the exact cards and their display order.',
                  buttonLabel: 'Open Products & Brands',
                  onPressed: () =>
                      context.go(HomeSectionsManagementScreen.routePath),
                ),
              ];
              return stacked
                  ? Column(
                      children: [
                        cards.first,
                        SizedBox(height: 14.h),
                        cards.last,
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: cards.first),
                        SizedBox(width: 16.w),
                        Expanded(child: cards.last),
                      ],
                    );
            },
          ),
          SizedBox(height: 24.h),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.mainDarkBlueColor.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.mainDarkBlueColor),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'Shop This Look uses both editors: Media controls the large item on the left; Products & Brands controls Slot 1 and Slot 2 on the right.',
                    style: TextStyles.cairo14DarkBlueRegular,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24.h),
          Text('Website map', style: TextStyles.cairo18DarkBlueBold),
          SizedBox(height: 4.h),
          Text(
            'Find the section below, then use the named editor. Every Media slot includes the current website preview.',
            style: TextStyles.cairo14greyBlueRegular,
          ),
          SizedBox(height: 14.h),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1050
                  ? 3
                  : constraints.maxWidth >= 650
                  ? 2
                  : 1;
              final width =
                  (constraints.maxWidth - ((columns - 1) * 12.w)) / columns;
              return Wrap(
                spacing: 12.w,
                runSpacing: 12.h,
                children: _areas
                    .map(
                      (area) => SizedBox(
                        width: width,
                        child: _AreaCard(area: area),
                      ),
                    )
                    .toList(),
              );
            },
          ),
          SizedBox(height: 22.h),
          Text(
            'Safe publishing checklist',
            style: TextStyles.cairo18DarkBlueBold,
          ),
          SizedBox(height: 8.h),
          const _Checklist(),
        ],
      ),
    );
  }
}

class _EditorCard extends StatelessWidget {
  const _EditorCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String description;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColors.greyBlueColor.withValues(alpha: 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.mainDarkBlueColor, size: 30.sp),
          SizedBox(height: 12.h),
          Text(title, style: TextStyles.cairo18DarkBlueBold),
          SizedBox(height: 5.h),
          Text(description, style: TextStyles.cairo14greyBlueRegular),
          SizedBox(height: 16.h),
          FilledButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.arrow_forward, size: 17),
            label: Text(buttonLabel),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.mainDarkBlueColor,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _AreaCard extends StatelessWidget {
  const _AreaCard({required this.area});

  final _StorefrontArea area;

  @override
  Widget build(BuildContext context) {
    final controlLabel = switch (area.control) {
      _StudioControl.media => 'Media',
      _StudioControl.products => 'Products & Brands',
      _StudioControl.both => 'Both editors',
    };
    return Container(
      constraints: BoxConstraints(minHeight: 132.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.greyBlueColor.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34.w,
            height: 34.w,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.mainDarkBlueColor,
              shape: BoxShape.circle,
            ),
            child: Text('${area.number}', style: TextStyles.cairo14WhiteBold),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(area.title, style: TextStyles.cairo16BlackBold),
                SizedBox(height: 3.h),
                Text(area.detail, style: TextStyles.cairo14greyBlueRegular),
                SizedBox(height: 8.h),
                Text(controlLabel, style: TextStyles.cairo14DarkBlueBold),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Checklist extends StatelessWidget {
  const _Checklist();

  static const items = [
    'Capture the current preview and copy before editing.',
    'Use a suitable crop and confirm video playback or poster frame.',
    'Test the destination: product, brand or collection.',
    'Refresh labees.qa and check desktop plus narrow mobile width.',
    'If the result is wrong, disable the override to restore the website default.',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items
          .map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: AppColors.approvedBadgeText,
                    size: 20.sp,
                  ),
                  SizedBox(width: 9.w),
                  Expanded(
                    child: Text(item, style: TextStyles.cairo14DarkBlueRegular),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

enum _StudioControl { media, products, both }

class _StorefrontArea {
  const _StorefrontArea({
    required this.number,
    required this.title,
    required this.detail,
    required this.control,
  });

  final int number;
  final String title;
  final String detail;
  final _StudioControl control;
}
