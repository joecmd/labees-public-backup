import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/features/products/presentation/screens/add_edit_product_screen.dart';

class StoreProductCard extends StatelessWidget {
  final String productId;
  final String name;
  final String price;
  final String? imageUrl;

  const StoreProductCard({
    super.key,
    required this.productId,
    required this.name,
    required this.price,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: AspectRatio(
            aspectRatio: 1,
            child: imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: imageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Container(
                      color: AppColors.offWhiteColor,
                      child: const Icon(
                        Icons.checkroom,
                        color: AppColors.greyBlueColor,
                      ),
                    ),
                    errorWidget: (_, _, _) => Container(
                      color: AppColors.offWhiteColor,
                      child: const Icon(
                        Icons.checkroom,
                        color: AppColors.greyBlueColor,
                      ),
                    ),
                  )
                : Container(
                    color: AppColors.offWhiteColor,
                    child: Icon(
                      Icons.checkroom,
                      size: 80.sp,
                      color: AppColors.greyBlueColor.withValues(alpha: 0.5),
                    ),
                  ),
          ),
        ),
        Gap(12.h),
        Text(
          name,
          style: TextStyle(
            fontFamily: FontFamilyHelper.changa,
            fontSize: 22.sp,
            fontWeight: FontWeightHelper.bold,
            color: AppColors.mainDarkBlueColor,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Gap(4.h),
        Text(
          price,
          style: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 18.sp,
            fontWeight: FontWeightHelper.regular,
            color: AppColors.greyBlueColor,
          ),
        ),
        Gap(12.h),
        SizedBox(
          height: 52.h,
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () =>
                context.go('${AddEditProductScreen.editRoutePath}/$productId'),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(
                color: AppColors.mainDarkBlueColor,
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30.r),
              ),
              padding: EdgeInsets.zero,
            ),
            child: Text(
              'View Details',
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 18.sp,
                fontWeight: FontWeightHelper.bold,
                color: AppColors.mainDarkBlueColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
