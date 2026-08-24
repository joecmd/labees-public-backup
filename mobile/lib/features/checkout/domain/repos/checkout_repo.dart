import 'package:dartz/dartz.dart';

import '../../../../core/network/api_error_handler.dart';
import '../../data/models/checkout_request_model.dart';
import '../../data/models/checkout_response_model.dart';
import '../../data/models/checkout_quote_model.dart';

abstract class CheckoutRepo {
  Future<Either<ApiErrorHandler, CheckoutResponseModel>> completeCheckout(
    CheckoutRequestModel request,
  );

  Future<Either<ApiErrorHandler, CheckoutQuoteModel>> quote(
    String brandId, {
    String? couponCode,
  });
}
