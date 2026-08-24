import 'package:flutter_test/flutter_test.dart';
import 'package:labees/features/reviews/data/models/reviews_response_model.dart';

void main() {
  test('my reviews response exposes the reviewed product', () {
    final response = ReviewsResponseModel.fromJson({
      'success': true,
      'data': {
        'reviews': [
          {
            'id': 'review-1',
            'rating': 5,
            'title': 'Great',
            'comment': 'Works well',
            'user': {'id': 'user-1', 'fullName': 'Yousef'},
            'product': {
              'id': 'product-1',
              'name': 'Eye Cream',
              'imageUrl': 'https://example.com/eye-cream.jpg',
            },
            'createdAt': '2026-07-16T00:00:00.000Z',
          },
        ],
        'pagination': {
          'currentPage': 1,
          'totalPages': 1,
          'totalItems': 1,
          'limit': 50,
        },
      },
    });

    expect(response.data.reviews.single.product?.id, 'product-1');
    expect(response.data.reviews.single.product?.name, 'Eye Cream');
  });
}
