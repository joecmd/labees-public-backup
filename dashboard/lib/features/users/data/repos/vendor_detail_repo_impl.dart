import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/users/data/apis/vendor_detail_api_service.dart';
import 'package:labees_dashboard/features/users/data/models/brand_owner_detail_model.dart';
import 'package:labees_dashboard/features/users/data/models/brand_owner_stats_model.dart';
import 'package:labees_dashboard/features/users/data/models/update_brand_owner_request_model.dart';
import 'package:labees_dashboard/features/users/data/models/vendor_product_model.dart';
import 'package:labees_dashboard/features/users/data/models/vendor_revenue_chart_model.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class VendorDetailRepoImpl {
  final VendorDetailApiService _apiService;

  VendorDetailRepoImpl(this._apiService);

  Future<Either<ApiErrorHandler, BrandOwnerDetailModel>> fetchVendorProfile(
    String brandOwnerId,
  ) async {
    try {
      final response = await _apiService.getBrandOwnerDetail(brandOwnerId);
      // API: data.brandOwner — unwrap the intermediate wrapper
      return Right(response.data!.brandOwner!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, BrandOwnerStatsModel>> fetchVendorStats(
    String brandOwnerId, {
    DashboardPeriod period = DashboardPeriod.monthly,
  }) async {
    try {
      final response = await _apiService.getBrandOwnerStats(
        brandOwnerId,
        period: period.name,
      );
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, VendorRevenueChartModel>> fetchVendorRevenue(
    String brandOwnerId, {
    DashboardPeriod period = DashboardPeriod.monthly,
  }) async {
    try {
      final response = await _apiService.getBrandOwnerRevenue(
        brandOwnerId,
        period: period.name,
      );
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  /// Returns the products page together with its pagination metadata so the
  /// embedded vendor-details table can paginate (the API supplies page/totalPages).
  Future<Either<ApiErrorHandler, VendorProductsListData>> fetchVendorProducts(
    String brandId, {
    int page = 1,
    int limit = 10,
    String? search,
  }) async {
    try {
      final response = await _apiService.getBrandProducts(
        brandId,
        page: page,
        limit: limit,
        search: search,
      );
      // API: data — { products, pagination }
      return Right(response.data ?? const VendorProductsListData());
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, void>> updateBrandOwner(
    String brandOwnerId,
    UpdateBrandOwnerRequestModel request,
  ) async {
    try {
      await _apiService.updateBrandOwner(brandOwnerId, request);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, void>> setCouponsEnabled(
    String brandOwnerId,
    bool enabled,
  ) async {
    try {
      await _apiService.setCouponsEnabled(brandOwnerId, {'enabled': enabled});
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, void>> deleteBrandOwner(
    String brandOwnerId,
  ) async {
    try {
      await _apiService.deleteBrandOwner(brandOwnerId);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
