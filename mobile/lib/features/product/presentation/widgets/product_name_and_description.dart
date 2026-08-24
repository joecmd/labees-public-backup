import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/features/product/presentation/widgets/size_guide_button.dart';

class ProductNameAndDescription extends StatelessWidget {
  const ProductNameAndDescription({super.key, required this.product});
  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(product.name, style: TextStyles.cairo20BlackBold),
        Gap(6.h),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: "${context.tr(LocaleKeys.product_productDescription)}: ",
                style: TextStyles.tajawal13BlackBold,
              ),
              TextSpan(
                text: product.description,
                style: TextStyles.tajawal13BlackRegular,
              ),
            ],
          ),
        ),
        if (product.sizeGuideUrl?.trim().isNotEmpty == true) ...[
          Gap(14.h),
          SizeGuideButton(url: product.sizeGuideUrl!),
        ],
      ],
    );
  }
}
