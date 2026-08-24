import 'package:flutter_test/flutter_test.dart';
import 'package:labees_dashboard/features/products/domain/product_size_options.dart';

void main() {
  test('footwear exposes EU shoe sizes rather than garment sizes', () {
    final sizes = productSizeOptionsForCollection('footwear');

    expect(sizes, containsAll(['EU 35', 'EU 40', 'EU 48']));
    expect(sizes, isNot(contains('S')));
    expect(sizes, isNot(contains('50 ML')));
  });

  test('beauty exposes volumes and clothing keeps garment sizes', () {
    expect(productSizeOptionsForCollection('beauty'), contains('100 ML'));
    expect(productSizeOptionsForCollection('women'), containsAll(['S', 'XL']));
  });
}
