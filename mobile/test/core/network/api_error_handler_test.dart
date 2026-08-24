import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labees/core/network/api_error_handler.dart';

void main() {
  test('extracts the message from a coded backend error object', () {
    final request = RequestOptions(path: '/checkout');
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
              'code': 'PRICE_CHANGED',
              'message': 'Some item prices have changed',
            },
          },
        ),
      ),
    );

    expect(handled.apiErrorModel.errorMessage, 'Some item prices have changed');
  });

  test('prefers precise validation details over the generic summary', () {
    final request = RequestOptions(path: '/checkout');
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
                  'field': 'shippingAddress.phone',
                  'message': 'Phone number must be at least 8 characters',
                  'code': 'too_small',
                },
              ],
            },
          },
        ),
      ),
    );

    expect(
      handled.apiErrorModel.errorMessage,
      'Phone number must be at least 8 characters',
    );
  });

  test('extracts legacy auth errors returned in the message field', () {
    final request = RequestOptions(path: '/auth/register-phone');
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
            'message': 'An account already uses this email',
          },
        ),
      ),
    );

    expect(
      handled.apiErrorModel.errorMessage,
      'An account already uses this email',
    );
  });
}
