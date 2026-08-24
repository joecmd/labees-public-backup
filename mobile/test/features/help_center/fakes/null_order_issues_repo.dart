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
import 'package:labees/features/help_center/domain/repos/order_issues_repo.dart';

class NullOrderIssuesRepo implements OrderIssuesRepo {
  @override
  Future<Either<ApiErrorModel, ImageUploadResponseModel>> uploadImage(File f) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderValidationResponseModel>> validateOrder(
          String id) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportMissingItem(
          String id, MissingItemRequestModel b) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportWrongItem(
          String id, WrongItemRequestModel b) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportDamagedItem(
          String id, DamagedItemRequestModel b) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportLateOrder(
          String id, LateOrderRequestModel b) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, CancelOrderResponseModel>> cancelOrder(
          String id, CancelOrderRequestModel b) =>
      throw UnimplementedError();
}
