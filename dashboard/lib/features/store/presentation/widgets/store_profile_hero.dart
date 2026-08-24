import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/helpers/image_url_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/features/store/presentation/screens/edit_store_profile_screen.dart';

/// Hero profile header: banner bg, circular avatar/logo, store name, Edit Profile button.
class StoreProfileHero extends StatelessWidget {
  const StoreProfileHero({
    super.key,
    this.brandName,
    this.imageUrl,
    this.coverUrl,
  });

  final String? brandName;
  final String? imageUrl;

  /// Store banner shown behind the header; falls back to a flat colour.
  final String? coverUrl;

  @override
  Widget build(BuildContext context) {
    final resolvedImageUrl = ImageHelper.getNullableImageUrl(imageUrl);
    final resolvedCoverUrl = ImageHelper.getNullableImageUrl(coverUrl);
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        // Top banner — store cover image if set, else a flat colour.
        Positioned.fill(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 280.h,
            width: double.infinity,
            color: AppColors.offWhiteColor,
            child: resolvedCoverUrl != null
                ? CachedNetworkImage(
                    imageUrl: resolvedCoverUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => const SizedBox.shrink(),
                    errorWidget: (_, _, _) => const SizedBox.shrink(),
                  )
                : null,
          ),
        ),
        Positioned.fill(
          top: 240.h,
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(decoration: BoxDecoration(color: Colors.white)),
        ),
        // White card rising from bottom with top rounded corners
        Positioned.fill(
          top: 140.h,
          left: 60.w,
          right: 60.w,
          bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30.r),
                topRight: Radius.circular(30.r),
              ),
            ),
          ),
        ),
        // Centered content
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Gap(40.h),
            // Circular avatar — live imageUrl or placeholder
            Container(
              width: 209.h,
              height: 209.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFFCCB3),
              ),
              child: ClipOval(
                child: resolvedImageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: resolvedImageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => const SizedBox.shrink(),
                        errorWidget: (_, _, _) =>
                            const Icon(Icons.storefront, color: Colors.white),
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.spa,
                              size: 40.sp,
                              color: Colors.brown[800],
                            ),
                            Gap(4.h),
                            Text(
                              'FASHION BRAND',
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: Colors.brown[800],
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            Gap(45.h),
            // Store name — live or fallback
            Text(
              brandName ?? 'My Store',
              style: TextStyle(
                fontFamily: FontFamilyHelper.changa,
                fontSize: 40.sp,
                fontWeight: FontWeightHelper.bold,
                color: AppColors.mainDarkBlueColor,
              ),
            ),
            Gap(24.h),
            // Edit Profile button
            AppTextButton(
              text: 'Edit Profile',
              onPressed: () => context.go(EditStoreProfileScreen.routePath),
              borderRadius: 16.r,
              buttonMinSize: Size(174.w, 56.h),
              textStyle: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 18.sp,
                fontWeight: FontWeightHelper.bold,
                color: Colors.white,
              ),
            ),
            Gap(36.h),
          ],
        ),
      ],
    );
  }
}
