import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/returns/data/apis/returns_api.dart';
import 'package:labees_dashboard/features/returns/data/models/issue_detail_model.dart';
import 'package:labees_dashboard/features/returns/data/models/issue_list_item_model.dart';
import 'package:labees_dashboard/features/returns/data/models/update_issue_status_request_model.dart';
import 'package:labees_dashboard/features/returns/data/models/vendor_issue_list_item_model.dart';
import 'package:retrofit/retrofit.dart';

part 'returns_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class ReturnsApiService {
  factory ReturnsApiService(Dio dio, {String baseUrl}) = _ReturnsApiService;

  @GET(ReturnsApi.issues)
  Future<IssueListApiResponse> getIssues({
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('status') String? status,
    @Query('type') String? type,
    @Query('search') String? search,
  });

  @GET(ReturnsApi.issueDetail)
  Future<IssueDetailApiResponse> getIssueDetail(
    @Path('orderId') String orderId,
    @Path('issueId') String issueId,
  );

  @PATCH(ReturnsApi.updateIssueStatus)
  Future<IssueDetailApiResponse> updateIssueStatus(
    @Path('orderId') String orderId,
    @Path('issueId') String issueId,
    @Body() UpdateIssueStatusRequestModel body,
  );

  @GET(ReturnsApi.vendorBrandIssues)
  Future<VendorIssuesListApiResponse> getBrandIssues(
    @Path('brandId') String brandId, {
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('status') String? status,
    @Query('type') String? type,
    @Query('search') String? search,
  });
}
