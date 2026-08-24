import 'package:flutter_test/flutter_test.dart';
import 'package:labees_dashboard/core/network/models/brand_name_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_item_model.dart';
import 'package:labees_dashboard/features/products/data/models/create_product_request_model.dart';
import 'package:labees_dashboard/features/products/data/models/update_product_request_model.dart';

void main() {
  test('create product serializes made-to-order metadata', () {
    final json = CreateProductRequestModel(
      name: const BrandName(en: BrandNameLocale(name: 'Bespoke Abaya')),
      originalPrice: 450,
      madeToOrder: true,
      measurementFields: const ['Length', 'Shoulder', 'Sleeves'],
      brandId: 'brand-1',
      categoryId: 'category-1',
      images: const ['/images/abaya.jpg'],
    ).toJson();

    expect(json['madeToOrder'], isTrue);
    expect(json['measurementFields'], ['Length', 'Shoulder', 'Sleeves']);
  });

  test('create product serializes the size guide URL', () {
    final json = CreateProductRequestModel(
      name: const BrandName(en: BrandNameLocale(name: 'Size Guide Abaya')),
      originalPrice: 450,
      brandId: 'brand-1',
      categoryId: 'category-1',
      images: const ['/images/abaya.jpg'],
      sizeGuideUrl: 'https://cdn.example.com/size-guide.pdf',
    ).toJson();

    expect(json['sizeGuideUrl'], 'https://cdn.example.com/size-guide.pdf');
  });

  test('update product preserves an empty size guide URL for clearing', () {
    final json = UpdateProductRequestModel(sizeGuideUrl: '').toJson();

    expect(json['sizeGuideUrl'], '');
  });

  test('order item parses snapshotted measurements', () {
    final item = OrderItemModel.fromJson({
      'product': {'id': 'product-1', 'name': 'Bespoke Abaya'},
      'measurements': {
        'values': {'Length': '142', 'Shoulder': '38'},
        'notes': 'Leave extra room at the sleeves',
      },
      'quantity': 1,
      'priceAtPurchase': 450,
      'lineTotal': 450,
    });

    expect(item.measurements?.values, {'Length': '142', 'Shoulder': '38'});
    expect(item.measurements?.notes, 'Leave extra room at the sleeves');
  });
}
