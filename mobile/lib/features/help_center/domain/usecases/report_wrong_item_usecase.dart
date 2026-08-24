import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/help_center/data/models/order_issue_response_model.dart';
import 'package:labees/features/help_center/data/models/wrong_item_request_model.dart';
import 'package:labees/features/help_center/domain/repos/order_issues_repo.dart';

class ReportWrongItemUsecase {
  final OrderIssuesRepo _repo;

  ReportWrongItemUsecase(this._repo);

  Future<Either<ApiErrorModel, OrderIssueResponseModel>> call(
          String orderId, WrongItemRequestModel body) =>
      _repo.reportWrongItem(orderId, body);
}
