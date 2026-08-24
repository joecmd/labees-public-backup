import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';

void main() {
  test('extracts ShipBee transition messages from coded backend errors', () {
    final request = RequestOptions(
      path: '/brands/brand-1/orders/order-1/status',
    );
    final handled = ApiErrorHandler.handle(
      DioException(
        requestOptions: request,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: request,
          statusCode: 409,
          statusMessage: 'Conflict',
          data: {
            'success': false,
            'error': {
              'code': 'DELIVERY_PICKUP_LOCATION_MISSING',
              'message':
                  'Set a store pickup pin and address before requesting a driver',
            },
          },
        ),
      ),
    );

    expect(
      handled.apiErrorModel.errorMessage,
      'Set a store pickup pin and address before requesting a driver',
    );
    expect(handled.apiErrorModel.statusCode, 409);
  });

  test('shows every backend validation detail with a friendly field name', () {
    final request = RequestOptions(path: '/products');
    final handled = ApiErrorHandler.handle(
      DioException(
        requestOptions: request,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: request,
          statusCode: 422,
          statusMessage: 'Unprocessable Entity',
          data: {
            'success': false,
            'error': {
              'type': 'validation_error',
              'message': 'The request contains invalid or missing data',
              'details': [
                {
                  'field': 'variants.0.size',
                  'message': 'Size or volume is required',
                },
                {'field': 'categoryId', 'message': 'Invalid ObjectId format'},
              ],
            },
          },
        ),
      ),
    );

    expect(
      handled.apiErrorModel.errorMessage,
      contains('Variant #1 size or volume: Size or volume is required'),
    );
    expect(
      handled.apiErrorModel.errorMessage,
      contains('Category: Invalid ObjectId format'),
    );
  });
}
