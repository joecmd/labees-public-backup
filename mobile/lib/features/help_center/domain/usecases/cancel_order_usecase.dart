import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/help_center/data/models/cancel_order_request_model.dart';
import 'package:labees/features/help_center/data/models/cancel_order_response_model.dart';
import 'package:labees/features/help_center/domain/repos/order_issues_repo.dart';

class CancelOrderUsecase {
  final OrderIssuesRepo _repo;

  CancelOrderUsecase(this._repo);

  Future<Either<ApiErrorModel, CancelOrderResponseModel>> call(
          String orderId, CancelOrderRequestModel body) =>
      _repo.cancelOrder(orderId, body);
}
