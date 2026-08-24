import 'package:dartz/dartz.dart';

import '../../../../core/network/api_error_handler.dart';
import '../../data/models/checkout_request_model.dart';
import '../../data/models/checkout_response_model.dart';
import '../repos/checkout_repo.dart';

class CompleteCheckoutUsecase {
  final CheckoutRepo _checkoutRepo;

  CompleteCheckoutUsecase(this._checkoutRepo);

  Future<Either<ApiErrorHandler, CheckoutResponseModel>> call(
    CheckoutRequestModel request,
  ) async {
    return await _checkoutRepo.completeCheckout(request);
  }
}
