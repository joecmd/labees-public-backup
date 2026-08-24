import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/core/widgets/product_price_text.dart';

class ProductPrice extends StatelessWidget {
  const ProductPrice({super.key, required this.product});
  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    // Snoonu-style: the price is the prominent element (large + bold). When
    // there's a discount, show the final price big and the original struck out.
    return ProductPriceText(
      product: product,
      currency: context.tr(LocaleKeys.product_qat),
      currentStyle: TextStyles.cairo18BlackBold,
      oldStyle: TextStyles.cairo13GreySemiBold,
    );
  }
}
