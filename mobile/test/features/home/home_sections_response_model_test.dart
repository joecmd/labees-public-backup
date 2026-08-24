import 'package:flutter_test/flutter_test.dart';
import 'package:labees/features/home/data/models/home_sections_response_model.dart';

void main() {
  test('parses the admin-controlled curated campaign', () {
    final response = HomeSectionsResponseModel.fromJson({
      'success': true,
      'data': {
        'curatedCampaign': [
          {
            'id': 'campaign-1',
            'section': 'curatedCampaign',
            'entityId': 'product-1',
            'imageUrl': 'https://cdn.example.com/curated.jpg',
            'product': {
              'id': 'product-1',
              'name': 'Qatar Edit',
              'originalPrice': 300,
              'price': 300,
              'imagePaths': ['https://cdn.example.com/product.jpg'],
              'brand': {'id': 'brand-1', 'name': 'Local Brand'},
              'category': {
                'id': 'category-1',
                'slug': 'women-dresses',
                'content': 'Dresses',
              },
            },
          },
        ],
        'popularBrands': [],
        'hotPicks': [],
        'latestDrops': [],
      },
    });

    expect(response.data?.curatedCampaign, hasLength(1));
    expect(
      response.data?.curatedCampaign.first.imageUrl,
      'https://cdn.example.com/curated.jpg',
    );
    expect(response.data?.curatedCampaign.first.product?.name, 'Qatar Edit');
  });
}
