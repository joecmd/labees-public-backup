import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/help_center/presentation/screens/help_center_screen.dart';
import 'package:labees/features/notifications/presentation/screens/notifications_settings_screen.dart';
import 'package:labees/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:labees/features/profile/presentation/screens/select_language_screen.dart';
import 'package:labees/core/widgets/app_section_item.dart';
import 'package:labees/core/widgets/app_section_with_header.dart';
import 'package:labees/features/addresses/presentation/screens/saved_addresses_screen.dart';
import 'package:labees/features/reviews/presentation/screens/my_reviews_screen.dart';
import 'package:labees/core/services/fashion_interaction_service.dart';

class ProfileSettingsSection extends StatelessWidget {
  const ProfileSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSectionWithHeader(
      sectionName: context.tr(LocaleKeys.profile_settings),
      children: [
        AppSectionItem(
          title: context.tr(LocaleKeys.profile_editProfile_editProfile),
          prefixIcon: Icons.person_outline,
          onTap: () {
            context.router.pushPath(EditProfileScreen.path);
          },
        ),
        AppSectionItem(
          title: context.tr(LocaleKeys.profile_savedAddresses),
          prefixIcon: Icons.location_on_outlined,
          onTap: () {
            context.router.pushPath(SavedAddressesScreen.path);
          },
        ),
        AppSectionItem(
          title: context.tr(LocaleKeys.profile_myReviews),
          prefixIcon: Icons.rate_review_outlined,
          onTap: () => context.router.pushPath(MyReviewsScreen.path),
        ),
        AppSectionItem(
          title: context.tr(LocaleKeys.profile_language_language),
          prefixIcon: Icons.language,
          trailingWidget: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Text(
              context.locale.languageCode.toUpperCase(),
              style: TextStyles.cairo16DarkBlueRegular,
            ),
          ),
          onTap: () {
            context.router.pushPath(SelectLanguageScreen.path);
          },
        ),
        AppSectionItem(
          title: context.tr(LocaleKeys.notifications_settings_title),
          prefixIcon: CupertinoIcons.bell,
          onTap: () {
            context.router.pushPath(NotificationsSettingsScreen.path);
          },
        ),
        const _FashionInsightsTile(),
        AppSectionItem(
          title: context.tr(LocaleKeys.help_center_title),
          prefixIcon: Icons.help_outline,
          onTap: () {
            context.router.pushPath(HelpCenterScreen.path);
          },
        ),
      ],
    );
  }
}

class _FashionInsightsTile extends StatefulWidget {
  const _FashionInsightsTile();

  @override
  State<_FashionInsightsTile> createState() => _FashionInsightsTileState();
}

class _FashionInsightsTileState extends State<_FashionInsightsTile> {
  bool? _enabled;

  @override
  void initState() {
    super.initState();
    FashionInteractionService.instance.isEnabled().then((value) {
      if (mounted) setState(() => _enabled = value);
    });
  }

  Future<void> _setEnabled(bool value) async {
    setState(() => _enabled = value);
    await FashionInteractionService.instance.setEnabled(value);
  }

  @override
  Widget build(BuildContext context) => AppSectionItem(
    title: context.tr(LocaleKeys.profile_fashionInsights),
    prefixIcon: Icons.auto_awesome_outlined,
    trailingWidget: Switch(
      value: _enabled ?? true,
      onChanged: _enabled == null ? null : _setEnabled,
    ),
    onTap: () => _setEnabled(!(_enabled ?? true)),
  );
}
