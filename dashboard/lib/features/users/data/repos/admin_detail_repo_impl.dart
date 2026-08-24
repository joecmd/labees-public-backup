import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/users/data/apis/admin_detail_api_service.dart';
import 'package:labees_dashboard/features/users/data/models/admin_detail_model.dart';
import 'package:labees_dashboard/features/users/data/models/update_admin_request_model.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class AdminDetailRepoImpl {
  final AdminDetailApiService _apiService;

  AdminDetailRepoImpl(this._apiService);

  Future<Either<ApiErrorHandler, AdminDetailModel>> getAdminDetail(
    String userId,
  ) async {
    try {
      final response = await _apiService.getAdminDetail(userId);
      return Right(response.data!.user!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, void>> updateAdmin(
    String userId,
    UpdateAdminRequestModel request,
  ) async {
    try {
      await _apiService.updateAdmin(userId, request);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
