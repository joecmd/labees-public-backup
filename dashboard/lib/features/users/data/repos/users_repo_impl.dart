import 'package:cross_file/cross_file.dart';
import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/helpers/image_url_helper.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/core/network/upload_api_service.dart';
import 'package:labees_dashboard/core/network/upload_multipart_helper.dart';
import 'package:labees_dashboard/features/admin/data/apis/admin_api_service.dart';
import 'package:labees_dashboard/features/users/data/apis/users_api_service.dart';
import 'package:labees_dashboard/features/users/data/models/brand_create_request_model.dart';
import 'package:labees_dashboard/features/users/data/models/brand_owner_detail_model.dart';
import 'package:labees_dashboard/features/users/data/models/brand_owner_list_item_model.dart';
import 'package:labees_dashboard/features/users/data/models/create_user_request_model.dart';
import 'package:labees_dashboard/features/users/data/models/user_stats_model.dart';
import 'package:labees_dashboard/features/users/data/models/user_audit_model.dart';
import 'package:labees_dashboard/features/users/data/models/users_list_response_model.dart';
import 'package:labees_dashboard/features/users/data/models/vendor_create_request_model.dart';

// Domain layer omitted: pure pass-through
class UsersRepoImpl {
  final UsersApiService _apiService;
  final AdminApiService _adminApiService;
  final UploadApiService _uploadService;

  UsersRepoImpl(this._apiService, this._adminApiService, this._uploadService);

  Future<Either<ApiErrorHandler, UsersListResponseModel>> getUsers({
    required int page,
    required int limit,
    String? search,
    UserRole? role,
    String? sort,
    String? order,
  }) async {
    try {
      final response = await _apiService.getUsers(
        page: page,
        limit: limit,
        search: search,
        role: _roleToParam(role),
        sort: sort,
        order: order,
      );
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, UserStatsModel>> getUserStats(
    DashboardPeriod period,
  ) async {
    try {
      final response = await _apiService.getUserStats(period.name);
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, BrandOwnersListResponseModel>> getBrandOwners({
    required int page,
    required int limit,
    String? search,
  }) async {
    try {
      final response = await _apiService.getBrandOwners(
        page: page,
        limit: limit,
        search: search,
      );
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, void>> setUserSuspension({
    required String userId,
    required bool suspended,
    String? reason,
  }) async {
    try {
      await _apiService.setUserSuspension(userId, {
        'suspended': suspended,
        if (reason?.trim().isNotEmpty ?? false) 'reason': reason!.trim(),
      });
      return const Right(null);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, List<UserAuditModel>>> getUserAudit(
    String userId,
  ) async {
    try {
      final response = await _apiService.getUserAudit(userId);
      return Right(response.data?.audit ?? const []);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, void>> updateUserRole(
    String userId,
    UserRole role,
  ) async {
    try {
      await _apiService.updateUserRole(userId, {
        'role': role == UserRole.admin ? 'admin' : 'customer',
      });
      return const Right(null);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, CreateUserResponseModel>> createUser(
    CreateUserRequestModel body,
  ) async {
    try {
      final response = await _apiService.createUser(body);
      return Right(response.data!.user!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, BrandOwnerDetailModel>> createBrandOwner(
    VendorCreateRequestModel body,
  ) async {
    try {
      final response = await _adminApiService.createBrandOwner(body);
      // API wraps the created user as `data.brandOwner`.
      return Right(response.data!.brandOwner!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, void>> createBrand(
    BrandCreateRequestModel body,
  ) async {
    try {
      await _adminApiService.createBrand(body);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, String>> uploadLogoImage(XFile image) async {
    try {
      final response = await _uploadService.uploadImage(
        await multipartFromXFile(image),
      );
      // Contract `logoUrl` is a full URL; if the upload returns a relative path
      // ImageHelper prefixes the host (full https URLs pass through unchanged).
      return Right(ImageHelper.getFullImageUrl(response.url));
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, void>> deleteVendorProduct(
    String productId,
  ) async {
    try {
      await _adminApiService.deleteProduct(productId);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  String? _roleToParam(UserRole? role) => switch (role) {
    UserRole.admin => 'admin',
    UserRole.superAdmin => 'super_admin',
    UserRole.brandOwner => 'brand_owner',
    UserRole.brandMember => 'brand_member',
    UserRole.customer => 'customer',
    null => null,
  };
}
