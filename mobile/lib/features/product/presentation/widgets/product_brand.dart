import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/core/helpers/image_url_helper.dart';

class ProductBrand extends StatelessWidget {
  const ProductBrand({super.key, required this.product});
  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20.w,
          backgroundColor: AppColors.blackColor,
          child: CircleAvatar(
            radius: 19.w,
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: ImageHelper.getFullImageUrl(product.brand.imageUrl ?? ""),
                errorWidget: (context, url, error) => Container(
                  color: AppColors.greyColor,
                  child: Center(
                    child: FittedBox(
                      child: Icon(
                        Icons.broken_image,
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                  ),
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        Gap(8.w),
        Text(
          product.brand.name ?? "",
          style: TextStyles.cairo13DarkBlueSemiBold,
        ),
      ],
    );
  }
}
