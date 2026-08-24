import 'package:flutter_test/flutter_test.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/models/product_model.dart';
import 'package:labees/features/cart/data/guest_cart_store.dart';
import 'package:labees/features/cart/data/models/add_to_cart_request_model.dart';
import 'package:labees/features/cart/data/models/add_to_cart_response_model.dart';
import 'package:labees/features/cart/data/models/cart_item_model.dart';
import 'package:labees/features/cart/data/models/cart_measurements_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const firstMeasurements = CartMeasurementsModel(
    values: {'Length': '142', 'Shoulder': '38'},
    notes: 'Leave extra room at the sleeves',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefHelper.initialiseSharedPreferences();
  });

  test('product response exposes made-to-order metadata', () {
    final product = ProductModel.fromJson({
      'id': 'product-1',
      'madeToOrder': true,
      'measurementFields': ['Length', 'Shoulder'],
    }).toEntity();

    expect(product.madeToOrder, isTrue);
    expect(product.measurementFields, ['Length', 'Shoulder']);
  });

  test('product response exposes the size guide URL', () {
    final product = ProductModel.fromJson({
      'id': 'product-1',
      'sizeGuideUrl': 'https://cdn.example.com/size-guide.png',
    }).toEntity();

    expect(product.sizeGuideUrl, 'https://cdn.example.com/size-guide.png');
  });

  test('add-to-cart request serializes the nested measurement payload', () {
    final json = AddToCartRequestModel(
      productId: 'product-1',
      variantIndex: 2,
      quantity: 1,
      measurements: firstMeasurements,
    ).toJson();

    expect(json, {
      'productId': 'product-1',
      'variantIndex': 2,
      'quantity': 1,
      'measurements': {
        'values': {'Length': '142', 'Shoulder': '38'},
        'notes': 'Leave extra room at the sleeves',
      },
    });
  });

  test('variantless product request omits variantIndex', () {
    final json = AddToCartRequestModel(
      productId: 'product-1',
      quantity: 1,
      measurements: firstMeasurements,
    ).toJson();

    expect(json, isNot(contains('variantIndex')));
  });

  test('cart response parses measurements for display', () {
    final item = CartItemModel.fromJson({
      'id': 'line-1',
      'measurements': {
        'values': {'Length': '142'},
        'notes': 'No shoulder pads',
      },
    });

    expect(item.measurements?.values, {'Length': '142'});
    expect(item.measurements?.notes, 'No shoulder pads');
  });

  test('add-to-cart response exposes the exact updated cart line', () {
    final response = AddToCartResponseModel.fromJson({
      'success': true,
      'data': {
        'cartId': 'cart-1',
        'item': {'id': 'line-7', 'quantity': 3, 'unitPrice': 120},
        'cartSummary': {'totalItems': 5, 'grandTotal': 600},
      },
    });

    expect(response.data?.item?.id, 'line-7');
    expect(response.data?.item?.quantity, 3);
    expect(response.data?.cartSummary?.totalItems, 5);
  });

  test('variant indexes merge duplicate named and hex black options', () {
    final product = ProductModel.fromJson({
      'id': 'jacket-974',
      'variants': [
        {
          'size': 'M',
          'color': '#000000',
          'colorHex': '#000000',
          'price': 100,
          'stock': 2,
          'imagePaths': ['black.jpg'],
        },
        {
          'size': 'M',
          'color': 'Black',
          'colorHex': '#1A1A1A',
          'price': 100,
          'stock': 2,
          'imagePaths': ['black.jpg'],
        },
        {
          'size': 'M',
          'color': 'White',
          'colorHex': '#FFFFFF',
          'price': 100,
          'stock': 2,
          'imagePaths': ['white.jpg'],
        },
      ],
    }).toEntity();

    expect(product.indexes.colors.keys, ['#000000', '#FFFFFF']);
    expect(product.indexes.colors['#000000'], {0, 1});
    expect(product.indexes.sizes['M'], {0, 1, 2});
    expect(product.variants[1].colorName, 'Black');
    expect(product.variants[2].color, '#FFFFFF');
  });

  test('guest cart persists measured lines and keeps them distinct', () async {
    await GuestCartStore.instance.addItem(
      productId: 'product-1',
      variantIndex: 0,
      measurements: firstMeasurements,
    );
    await GuestCartStore.instance.addItem(
      productId: 'product-1',
      variantIndex: 0,
      measurements: const CartMeasurementsModel(
        values: {'Length': '148', 'Shoulder': '40'},
      ),
    );

    final items = await GuestCartStore.instance.load();
    final mergePayload = await GuestCartStore.instance.mergePayload();

    expect(items, hasLength(2));
    expect(items.map((item) => item.measurements?.values['Length']), [
      '142',
      '148',
    ]);
    expect(mergePayload[0]['measurements'], {
      'values': {'Length': '142', 'Shoulder': '38'},
      'notes': 'Leave extra room at the sleeves',
    });
  });

  test('adding an item refreshes an old guest-cart price and total', () async {
    await GuestCartStore.instance.addItem(productId: 'product-1', quantity: 1);

    final summary = await GuestCartStore.instance.addItem(
      productId: 'product-1',
      quantity: 2,
      unitPrice: 100,
    );

    final items = await GuestCartStore.instance.load();
    expect(items.single.quantity, 3);
    expect(items.single.unitPrice, 100);
    expect(summary.totalItems, 3);
    expect(summary.grandTotal, 300);
  });
}
