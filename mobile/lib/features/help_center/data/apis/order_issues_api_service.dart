import 'dart:io';
import 'package:dio/dio.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:retrofit/retrofit.dart';
import 'package:labees/features/help_center/data/apis/order_issues_api_constants.dart';
import 'package:labees/features/help_center/data/models/cancel_order_request_model.dart';
import 'package:labees/features/help_center/data/models/cancel_order_response_model.dart';
import 'package:labees/features/help_center/data/models/damaged_item_request_model.dart';
import 'package:labees/features/help_center/data/models/image_upload_response_model.dart';
import 'package:labees/features/help_center/data/models/late_order_request_model.dart';
import 'package:labees/features/help_center/data/models/missing_item_request_model.dart';
import 'package:labees/features/help_center/data/models/order_issue_response_model.dart';
import 'package:labees/features/help_center/data/models/order_validation_response_model.dart';
import 'package:labees/features/help_center/data/models/wrong_item_request_model.dart';

part 'order_issues_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class OrderIssuesApiService {
  factory OrderIssuesApiService(Dio dio, {String? baseUrl}) =
      _OrderIssuesApiService;

  // Independent copy — no cross-feature import from orders feature
  @GET(OrderIssuesApiConstants.getOrderDetails)
  Future<OrderValidationResponseModel> validateOrder(
    @Path('orderId') String orderId,
  );

  @MultiPart()
  @POST(OrderIssuesApiConstants.uploadImage)
  Future<ImageUploadResponseModel> uploadImage(
    @Part(name: 'file') File imageFile,
  );

  @POST(OrderIssuesApiConstants.reportMissingItem)
  Future<OrderIssueResponseModel> reportMissingItem(
    @Path('orderId') String orderId,
    @Body() MissingItemRequestModel body,
  );

  @POST(OrderIssuesApiConstants.reportWrongItem)
  Future<OrderIssueResponseModel> reportWrongItem(
    @Path('orderId') String orderId,
    @Body() WrongItemRequestModel body,
  );

  @POST(OrderIssuesApiConstants.cancelOrder)
  Future<CancelOrderResponseModel> cancelOrder(
    @Path('orderId') String orderId,
    @Body() CancelOrderRequestModel body,
  );

  @POST(OrderIssuesApiConstants.reportLateOrder)
  Future<OrderIssueResponseModel> reportLateOrder(
    @Path('orderId') String orderId,
    @Body() LateOrderRequestModel body,
  );

  @POST(OrderIssuesApiConstants.reportDamagedItem)
  Future<OrderIssueResponseModel> reportDamagedItem(
    @Path('orderId') String orderId,
    @Body() DamagedItemRequestModel body,
  );
}
