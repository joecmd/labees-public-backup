import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/vendor/data/apis/vendor_dashboard_api_service.dart';
import 'package:labees_dashboard/features/vendor/data/models/brand_model.dart';

class BrandService {
  final VendorDashboardApiService _api;

  BrandModel? _brand;

  BrandService(this._api);

  String? get brandId => _brand?.id;
  BrandModel? get brand => _brand;

  /// Returns the brand id, priming the cache first if it isn't loaded yet.
  /// Defense-in-depth for the router guard: brand-scoped fetches call this so a
  /// missed/failed prime (e.g. a transient `/brands/me` failure on web reload)
  /// is retried at the point of use rather than silently yielding a null id.
  /// [init] no-ops when the cache is already warm and never throws.
  Future<String?> ensureBrandId() async {
    if (_brand == null) await init();
    return brandId;
  }

  Future<Either<ApiErrorHandler, BrandModel>> init() async {
    if (_brand != null) return Right(_brand!);
    try {
      final response = await _api.getMyBrand(localized: false);
      final brand = response.data?.brand;
      if (brand == null) {
        return Left(ApiErrorHandler.handle(Exception('Brand data not found')));
      }
      _brand = brand;
      return Right(brand);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  /// Force a fresh fetch of `/brands/me`, bypassing the cache. Use to prime the
  /// cache at login and to refresh it after a brand edit so the singleton never
  /// serves a stale brand (e.g. an out-of-date logo).
  Future<Either<ApiErrorHandler, BrandModel>> refresh() async {
    _brand = null;
    return init();
  }

  void dispose() {
    _brand = null;
  }
}
