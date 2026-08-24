import 'package:flutter_test/flutter_test.dart';
import 'package:labees/core/helpers/product_pricing.dart';

void main() {
  test('percentage discounts support fractional derived offer rates', () {
    expect(
      productDiscountRate(
        originalPrice: 120,
        discount: 16.6667,
        discountType: 'percentage',
      ),
      closeTo(1 / 6, 0.00001),
    );
  });

  test('legacy fixed discounts become a proportional variant rate', () {
    expect(
      productDiscountRate(
        originalPrice: 200,
        discount: 50,
        discountType: 'fixed',
      ),
      0.25,
    );
  });
}
