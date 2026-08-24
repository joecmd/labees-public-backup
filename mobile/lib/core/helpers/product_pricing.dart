import 'package:labees/features/product/domain/entities/product_entity.dart';

double productDiscountRate({
  required double originalPrice,
  required num discount,
  required String discountType,
}) {
  if (discount <= 0 || originalPrice <= 0) return 0;
  if (discountType == 'percentage') {
    return (discount / 100).clamp(0, 1).toDouble();
  }
  if (discountType == 'fixed') {
    return (discount / originalPrice).clamp(0, 1).toDouble();
  }
  return 0;
}

double effectiveProductPrice(ProductEntity product, [double? regularPrice]) {
  final rate = productDiscountRate(
    originalPrice: product.originalPrice,
    discount: product.discount,
    discountType: product.discountType,
  );
  return ((regularPrice ?? product.originalPrice) * (1 - rate) * 100).round() /
      100;
}
