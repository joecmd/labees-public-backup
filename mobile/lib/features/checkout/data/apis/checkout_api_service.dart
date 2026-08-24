import 'package:dio/dio.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:retrofit/retrofit.dart';

import 'checkout_api_constants.dart';
import '../models/checkout_request_model.dart';
import '../models/checkout_response_model.dart';
import '../models/checkout_quote_model.dart';

part 'checkout_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class CheckoutApiService {
  factory CheckoutApiService(Dio dio, {String? baseUrl}) = _CheckoutApiService;

  @POST(CheckoutApiConstants.completeCheckout)
  Future<CheckoutResponseModel> completeCheckout(
    @Body() CheckoutRequestModel request,
  );

  @POST('/checkout/quote')
  Future<CheckoutQuoteResponse> quote(@Body() Map<String, dynamic> body);
}
