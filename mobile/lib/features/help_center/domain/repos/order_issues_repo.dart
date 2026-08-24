import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/help_center/data/models/cancel_order_request_model.dart';
import 'package:labees/features/help_center/data/models/cancel_order_response_model.dart';
import 'package:labees/features/help_center/data/models/damaged_item_request_model.dart';
import 'package:labees/features/help_center/data/models/image_upload_response_model.dart';
import 'package:labees/features/help_center/data/models/late_order_request_model.dart';
import 'package:labees/features/help_center/data/models/missing_item_request_model.dart';
import 'package:labees/features/help_center/data/models/order_issue_response_model.dart';
import 'package:labees/features/help_center/data/models/order_validation_response_model.dart';
import 'package:labees/features/help_center/data/models/wrong_item_request_model.dart';

abstract class OrderIssuesRepo {
  Future<Either<ApiErrorModel, OrderValidationResponseModel>> validateOrder(
    String orderId,
  );

  Future<Either<ApiErrorModel, ImageUploadResponseModel>> uploadImage(
    File imageFile,
  );

  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportMissingItem(
    String orderId,
    MissingItemRequestModel body,
  );

  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportWrongItem(
    String orderId,
    WrongItemRequestModel body,
  );

  Future<Either<ApiErrorModel, CancelOrderResponseModel>> cancelOrder(
    String orderId,
    CancelOrderRequestModel body,
  );

  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportLateOrder(
    String orderId,
    LateOrderRequestModel body,
  );

  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportDamagedItem(
    String orderId,
    DamagedItemRequestModel body,
  );
}
