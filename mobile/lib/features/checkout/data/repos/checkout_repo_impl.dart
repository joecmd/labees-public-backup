import 'package:dartz/dartz.dart';

import '../../../../core/network/api_error_handler.dart';
import '../../data/apis/checkout_api_service.dart';
import '../../data/models/checkout_request_model.dart';
import '../../data/models/checkout_response_model.dart';
import '../../data/models/checkout_quote_model.dart';
import '../../domain/repos/checkout_repo.dart';

class CheckoutRepoImpl implements CheckoutRepo {
  final CheckoutApiService _checkoutApiService;

  CheckoutRepoImpl(this._checkoutApiService);

  @override
  Future<Either<ApiErrorHandler, CheckoutResponseModel>> completeCheckout(
    CheckoutRequestModel request,
  ) async {
    try {
      final response = await _checkoutApiService.completeCheckout(request);
      if (response.success != true || response.data?.order?.id == null) {
        throw const FormatException(
          'Checkout response did not contain an order',
        );
      }
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<Either<ApiErrorHandler, CheckoutQuoteModel>> quote(
    String brandId, {
    String? couponCode,
  }) async {
    try {
      final response = await _checkoutApiService.quote({
        'brandId': brandId,
        if (couponCode != null && couponCode.trim().isNotEmpty)
          'couponCode': couponCode.trim(),
      });
      final quote = response.data;
      if (quote == null) throw Exception('Checkout quote is missing');
      return Right(quote);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }
}
