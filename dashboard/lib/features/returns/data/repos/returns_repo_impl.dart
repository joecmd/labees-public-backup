import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/returns/data/apis/returns_api_service.dart';
import 'package:labees_dashboard/features/returns/data/models/issue_detail_model.dart';
import 'package:labees_dashboard/features/returns/data/models/issue_list_item_model.dart';
import 'package:labees_dashboard/features/returns/data/models/update_issue_status_request_model.dart';
import 'package:labees_dashboard/features/returns/data/models/vendor_issue_list_item_model.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class ReturnsRepoImpl {
  final ReturnsApiService _apiService;

  ReturnsRepoImpl(this._apiService);

  Future<Either<ApiErrorHandler, IssuesListResponseModel>> getIssues({
    required int page,
    required int limit,
    String? status,
    String? type,
    String? search,
  }) async {
    try {
      final response = await _apiService.getIssues(
        page: page,
        limit: limit,
        status: status,
        type: type,
        search: search,
      );
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, IssueDetailModel>> getIssueDetail(
    String orderId,
    String issueId,
  ) async {
    try {
      final response = await _apiService.getIssueDetail(orderId, issueId);
      return Right(response.data!.issue!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, IssueDetailModel>> updateIssueStatus(
    String orderId,
    String issueId,
    UpdateIssueStatusRequestModel body,
  ) async {
    try {
      final response =
          await _apiService.updateIssueStatus(orderId, issueId, body);
      return Right(response.data!.issue!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, VendorIssuesListData>> getBrandIssues({
    required String brandId,
    required int page,
    required int limit,
    String? status,
    String? type,
    String? search,
  }) async {
    try {
      final response = await _apiService.getBrandIssues(
        brandId,
        page: page,
        limit: limit,
        status: status,
        type: type,
        search: search,
      );
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
