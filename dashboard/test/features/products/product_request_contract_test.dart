import 'package:flutter_test/flutter_test.dart';
import 'package:labees_dashboard/core/network/models/brand_name_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_detail_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_variant_request_model.dart';

void main() {
  test('variant update uses backend product and index contract', () {
    final json = UpdateVariantRequestModel(
      productId: '507f1f77bcf86cd799439011',
      variantIndex: 2,
      variant: const ProductVariantBody(stock: 10),
    ).toJson();

    expect(json['productId'], '507f1f77bcf86cd799439011');
    expect(json['variantIndex'], 2);
    expect(json, isNot(contains('variantId')));
  });

  test('variant delete uses backend product and index contract', () {
    final json = const DeleteVariantRequestModel(
      productId: '507f1f77bcf86cd799439011',
      variantIndex: 1,
    ).toJson();

    expect(json, {'productId': '507f1f77bcf86cd799439011', 'variantIndex': 1});
  });

  test('size-only variant omits color fields', () {
    final json = const ProductVariantBody(
      size: '43',
      price: 250,
      stock: 5,
      imagePaths: ['https://example.com/shoe.jpg'],
    ).toJson();

    expect(json['size'], '43');
    expect(json, isNot(contains('color')));
    expect(json, isNot(contains('colorHex')));
  });

  test('bilingual product detail preserves each language', () {
    final detail = ProductDetailModel.fromJson({
      'id': '507f1f77bcf86cd799439011',
      'name': {
        'en': {'name': 'Running Shoes', 'description': 'Running Shoes'},
        'ar': {'name': 'حذاء جري', 'description': 'حذاء جري'},
      },
      'description': {
        'en': {'name': 'Lightweight shoes', 'description': 'Lightweight shoes'},
        'ar': {'name': 'حذاء خفيف', 'description': 'حذاء خفيف'},
      },
    });

    expect(detail.name?.en?.name, 'Running Shoes');
    expect(detail.name?.ar?.name, 'حذاء جري');
    expect(detail.description?.en?.name, 'Lightweight shoes');
    expect(detail.description?.ar?.name, 'حذاء خفيف');

    final requestJson = BrandName(
      en: BrandNameLocale(name: detail.name?.en?.name),
      ar: BrandNameLocale(name: detail.name?.ar?.name),
    ).toJson();
    expect((requestJson['en'] as BrandNameLocale).name, 'Running Shoes');
    expect((requestJson['ar'] as BrandNameLocale).name, 'حذاء جري');
  });
}
