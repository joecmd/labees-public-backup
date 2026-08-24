import 'package:flutter_test/flutter_test.dart';
import 'package:labees/features/orders/data/models/shipping_address_model.dart';

void main() {
  test('joins only non-empty, non-junk parts', () {
    final a = ShippingAddressModel(
      street: 'Al Waab St',
      city: 'Doha',
      postalCode: null,
      country: 'Qatar',
    );
    expect(a.formatted, 'Al Waab St, Doha, Qatar');
  });

  test('strips placeholder junk and never leaks N/A or stray commas', () {
    final a = ShippingAddressModel(
      street: 'N/A',
      city: 'Doha',
      postalCode: '-',
      country: 'null',
    );
    expect(a.formatted, 'Doha');
  });

  test('all-junk / all-null yields empty (caller decides fallback)', () {
    expect(ShippingAddressModel(street: 'N/A', city: '.').formatted, '');
    expect(ShippingAddressModel().formatted, '');
  });
}
