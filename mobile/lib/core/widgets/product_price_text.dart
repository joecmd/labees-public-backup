import 'package:flutter/material.dart';
import 'package:labees/core/helpers/product_pricing.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';

class ProductPriceText extends StatelessWidget {
  const ProductPriceText({
    super.key,
    required this.product,
    required this.currentStyle,
    this.oldStyle,
    this.currency = 'QAR',
  });

  final ProductEntity product;
  final TextStyle currentStyle;
  final TextStyle? oldStyle;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final current = product.price > 0
        ? product.price
        : effectiveProductPrice(product);
    final hasOffer = product.discount > 0 && current < product.originalPrice;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${current.toStringAsFixed(2)} $currency',
            style: hasOffer
                ? currentStyle.copyWith(color: AppColors.redColor)
                : currentStyle,
          ),
          if (hasOffer) ...[
            const TextSpan(text: '  '),
            TextSpan(
              text: '${product.originalPrice.toStringAsFixed(2)} $currency',
              style: (oldStyle ?? currentStyle).copyWith(
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ],
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
