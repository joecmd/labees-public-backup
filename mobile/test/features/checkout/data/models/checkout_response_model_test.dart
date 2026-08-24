import 'package:flutter_test/flutter_test.dart';
import 'package:labees/features/checkout/data/models/checkout_response_model.dart';

void main() {
  test(
    'parses the current checkout order and cartUpdated response contract',
    () {
      final response = CheckoutResponseModel.fromJson({
        'success': true,
        'message': 'Order placed successfully',
        'data': {
          'order': {
            'id': 'order-1',
            'trackingId': 'LB-1001',
            'brand': {'id': 'brand-1', 'name': 'Pronto'},
            'items': <Object>[],
            'total': 220,
            'status': 'pending',
            'createdAt': '2026-07-16T00:00:00.000Z',
          },
          'cartUpdated': {'remainingItems': 2, 'remainingBrands': 1},
        },
      });

      expect(response.success, isTrue);
      expect(response.data?.order?.id, 'order-1');
      expect(response.data?.order?.trackingId, 'LB-1001');
      expect(response.data?.cartUpdated?.remainingItems, 2);
      expect(response.data?.cartUpdated?.remainingBrands, 1);
    },
  );
}
