import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/help_center/data/apis/order_issues_api_service.dart';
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

class OrderIssuesRepoImpl implements OrderIssuesRepo {
  final OrderIssuesApiService _apiService;

  OrderIssuesRepoImpl(this._apiService);

  @override
  Future<Either<ApiErrorModel, OrderValidationResponseModel>> validateOrder(
      String orderId) async {
    try {
      final response = await _apiService.validateOrder(orderId);
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, ImageUploadResponseModel>> uploadImage(
      File imageFile) async {
    try {
      final response = await _apiService.uploadImage(imageFile);
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportMissingItem(
      String orderId, MissingItemRequestModel body) async {
    try {
      final response = await _apiService.reportMissingItem(orderId, body);
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportWrongItem(
      String orderId, WrongItemRequestModel body) async {
    try {
      final response = await _apiService.reportWrongItem(orderId, body);
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, CancelOrderResponseModel>> cancelOrder(
      String orderId, CancelOrderRequestModel body) async {
    try {
      final response = await _apiService.cancelOrder(orderId, body);
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportLateOrder(
      String orderId, LateOrderRequestModel body) async {
    try {
      final response = await _apiService.reportLateOrder(orderId, body);
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportDamagedItem(
      String orderId, DamagedItemRequestModel body) async {
    try {
      final response = await _apiService.reportDamagedItem(orderId, body);
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }
}
