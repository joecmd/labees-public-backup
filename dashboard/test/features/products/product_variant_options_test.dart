import 'package:flutter_test/flutter_test.dart';
import 'package:labees_dashboard/features/products/domain/product_variant_options.dart';

void main() {
  test('no selections creates no variants', () {
    final options = buildProductVariantOptions(sizes: [], colorHexes: []);
    expect(options, isEmpty);
  });

  test('shoe sizes do not require a color', () {
    final options = buildProductVariantOptions(
      sizes: ['42', '43'],
      colorHexes: [],
    );
    expect(options.map((option) => option.size), ['42', '43']);
    expect(options.every((option) => option.colorHex == null), isTrue);
  });

  test('colors do not require a size', () {
    final options = buildProductVariantOptions(
      sizes: [],
      colorHexes: ['#000000', '#FFFFFF'],
    );
    expect(options.every((option) => option.size == null), isTrue);
    expect(options.map((option) => option.colorHex), ['#000000', '#FFFFFF']);
  });

  test('sizes and colors create their cartesian product', () {
    final options = buildProductVariantOptions(
      sizes: ['S', 'M'],
      colorHexes: ['#000000', '#FFFFFF'],
    );
    expect(options, hasLength(4));
    expect(options.map((option) => '${option.size}:${option.colorHex}'), [
      'S:#000000',
      'S:#FFFFFF',
      'M:#000000',
      'M:#FFFFFF',
    ]);
  });
}
