import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/brands/presentation/widgets/brand_follow_button.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';
import 'package:url_launcher/url_launcher.dart';

class BrandProfileDetails extends StatelessWidget {
  const BrandProfileDetails({super.key, required this.brand});
  final BrandModel brand;

  String? _qatarPhone(String? value) {
    final digits = value?.replaceAll(RegExp(r'\D'), '') ?? '';
    if (digits.isEmpty) return null;
    if (digits.startsWith('974')) return '+$digits';
    if (digits.length == 8) return '+974$digits';
    return value?.trim();
  }

  String? _whatsappUrl(String? value) {
    final phone = _qatarPhone(value);
    if (phone == null) return null;
    return 'https://wa.me/${phone.replaceAll(RegExp(r'\D'), '')}';
  }

  @override
  Widget build(BuildContext context) {
    final cover = brand.coverUrl?.trim().isNotEmpty == true
        ? brand.coverUrl
        : brand.displayImageUrl;
    final logo = brand.logoUrl?.trim().isNotEmpty == true
        ? brand.logoUrl
        : brand.displayImageUrl;
    return Column(
      children: [
        // Store cover banner: wide image strip with the circular logo overlaid
        // at the bottom (the store's imageUrl doubles as the cover).
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: SizedBox(
                width: double.infinity,
                height: 140.h,
                child: CatalogAssetImage(
                  imageUrl: cover,
                  fallbackAsset: CatalogAssets.brand(brand.name),
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
            ),
            // Logo overlaps the bottom edge of the banner.
            Positioned(
              bottom: -40.h,
              child: Container(
                width: 96.w,
                height: 96.w,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.whiteColor,
                  border: Border.all(color: AppColors.whiteColor, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.blackColor.withAlpha(40),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: CatalogAssetImage(
                  imageUrl: logo,
                  fallbackAsset: CatalogAssets.brand(brand.name),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
        Gap(52.h),
        Text(
          brand.name ?? "",
          style: TextStyles.cairo22DarkBlueBold,
          textAlign: TextAlign.center,
        ),
        Text(
          brand.description ?? "",
          style: TextStyles.cairo16GreyBlueRegular,
          textAlign: TextAlign.center,
        ),
        Gap(16.h),
        if (_qatarPhone(brand.contact?.phone) != null ||
            _whatsappUrl(brand.contact?.whatsapp) != null) ...[
          Row(
            children: [
              if (_qatarPhone(brand.contact?.phone) != null)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => launchUrl(
                      Uri(scheme: 'tel', path: _qatarPhone(brand.contact?.phone)),
                      mode: LaunchMode.externalApplication,
                    ),
                    icon: const Icon(Icons.phone_outlined),
                    label: const Text('Call'),
                  ),
                ),
              if (_qatarPhone(brand.contact?.phone) != null &&
                  _whatsappUrl(brand.contact?.whatsapp) != null)
                Gap(10.w),
              if (_whatsappUrl(brand.contact?.whatsapp) != null)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => launchUrl(
                      Uri.parse(_whatsappUrl(brand.contact?.whatsapp)!),
                      mode: LaunchMode.externalApplication,
                    ),
                    icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 18),
                    label: const Text('WhatsApp'),
                  ),
                ),
            ],
          ),
          Gap(8.h),
        ],
        BrandFollowButton(
          brandId: brand.id!,
          // Initial value only — BrandsCubit.checkIfFollowing (called on the
          // profile screen) emits followSuccess(brandId, true) if the user
          // already follows this brand, and the button updates itself.
          isFollowing: false,
          isCompact: false, // Use full-width button for profile detail
        ),
      ],
    );
  }
}
