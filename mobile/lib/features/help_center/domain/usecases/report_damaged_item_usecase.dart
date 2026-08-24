import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/help_center/data/models/damaged_item_request_model.dart';
import 'package:labees/features/help_center/data/models/order_issue_response_model.dart';
import 'package:labees/features/help_center/domain/repos/order_issues_repo.dart';

class ReportDamagedItemUsecase {
  final OrderIssuesRepo _repo;

  ReportDamagedItemUsecase(this._repo);

  Future<Either<ApiErrorModel, OrderIssueResponseModel>> call(
          String orderId, DamagedItemRequestModel body) =>
      _repo.reportDamagedItem(orderId, body);
}
