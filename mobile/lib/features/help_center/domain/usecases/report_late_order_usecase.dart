import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/help_center/data/models/late_order_request_model.dart';
import 'package:labees/features/help_center/data/models/order_issue_response_model.dart';
import 'package:labees/features/help_center/domain/repos/order_issues_repo.dart';

class ReportLateOrderUsecase {
  final OrderIssuesRepo _repo;

  ReportLateOrderUsecase(this._repo);

  Future<Either<ApiErrorModel, OrderIssueResponseModel>> call(
          String orderId, LateOrderRequestModel body) =>
      _repo.reportLateOrder(orderId, body);
}
