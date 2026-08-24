import 'package:flutter_test/flutter_test.dart';
import 'package:labees_dashboard/features/home_sections/data/models/home_section_model.dart';
import 'package:labees_dashboard/features/home_sections/data/models/home_section_request_model.dart';

void main() {
  test('parses populated admin entries and their source images', () {
    final response = HomeSectionsListResponse.fromJson({
      'success': true,
      'data': {
        'entries': [
          {
            'id': 'entry-1',
            'section': 'popularBrands',
            'entityId': 'brand-1',
            'imageUrl': '/uploads/source-logo.png',
            'isActive': true,
            'order': 2,
            'brand': {'id': 'brand-1', 'name': 'Qatar Brand'},
          },
          {
            'id': 'entry-2',
            'section': 'hotPicks',
            'entityId': 'product-1',
            'isActive': false,
            'order': 0,
            'product': {
              'id': 'product-1',
              'name': 'Eye Cream',
              'imagePaths': ['/uploads/product.png'],
            },
          },
        ],
      },
    });

    expect(response.entries, hasLength(2));
    expect(response.entries.first.title, 'Qatar Brand');
    expect(response.entries.first.imageUrl, '/uploads/source-logo.png');
    expect(response.entries.last.title, 'Eye Cream');
    expect(response.entries.last.imageUrl, '/uploads/product.png');
    expect(response.entries.last.isActive, isFalse);
  });

  test('serializes the selected entity and display controls', () {
    const request = HomeSectionRequestModel(
      section: 'latestDrops',
      entityId: 'product-2',
      imageUrl: '/uploads/custom-drop.png',
      isActive: true,
      order: 3,
    );

    expect(request.toJson(), {
      'section': 'latestDrops',
      'entityId': 'product-2',
      'imageUrl': '/uploads/custom-drop.png',
      'isActive': true,
      'order': 3,
    });
  });
}
