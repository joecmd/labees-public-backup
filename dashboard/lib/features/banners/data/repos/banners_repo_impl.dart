import 'package:cross_file/cross_file.dart';
import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/core/network/upload_api_service.dart';
import 'package:labees_dashboard/core/network/upload_multipart_helper.dart';
import 'package:labees_dashboard/features/banners/data/apis/banners_api_service.dart';
import 'package:labees_dashboard/features/banners/data/models/banner_model.dart';
import 'package:labees_dashboard/features/banners/data/models/banner_request_model.dart';
import 'package:labees_dashboard/features/banners/data/models/banner_target_option_model.dart';

// Domain layer omitted: pure pass-through
class BannersRepoImpl {
  final BannersApiService _apiService;
  final UploadApiService _uploadApiService;

  BannersRepoImpl(this._apiService, this._uploadApiService);

  Future<Either<ApiErrorHandler, List<BannerModel>>> fetchBanners() async {
    try {
      final response = await _apiService.getBanners(page: 1, limit: 100);
      return Right(response.data?.banners ?? []);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, String>> uploadImage(XFile image) async {
    try {
      final response = await _uploadApiService.uploadImage(
        await multipartFromXFile(image),
      );
      return Right(response.url);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> createBanner(
    BannerRequestModel body,
  ) async {
    try {
      await _apiService.createBanner(body);
      return const Right(unit);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> updateBanner(
    String id,
    BannerRequestModel body,
  ) async {
    try {
      await _apiService.updateBanner(id, body);
      return const Right(unit);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> deleteBanner(String id) async {
    try {
      await _apiService.deleteBanner(id);
      return const Right(unit);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  // ── Target-picker lookups ──────────────────────────────────────────────────

  Future<Either<ApiErrorHandler, List<BannerTargetOption>>> fetchBrandOptions({
    String? search,
  }) async {
    try {
      final res = await _apiService.listBrands(search: search, limit: 50);
      return Right(_parseOptions(res.data, 'brands'));
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, List<BannerTargetOption>>>
  fetchProductOptions({String? search}) async {
    try {
      final res = await _apiService.listProducts(search: search, limit: 50);
      return Right(_parseOptions(res.data, 'products'));
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, List<BannerTargetOption>>>
  fetchCategoryOptions() async {
    try {
      final res = await _apiService.listCategories(limit: 100);
      return Right(_parseOptions(res.data, 'categories'));
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  /// Normalizes a `{ data: { <listKey>: [ {id|_id, name} ] } }` envelope into
  /// [BannerTargetOption]s. `name` may be a plain string (localized=true) or a
  /// bilingual `{en:{name}}` object — both are handled so the label is never
  /// blank.
  List<BannerTargetOption> _parseOptions(dynamic body, String listKey) {
    if (body is! Map) return const [];
    final data = body['data'];
    if (data is! Map) return const [];
    final list = data[listKey];
    if (list is! List) return const [];
    final options = <BannerTargetOption>[];
    for (final item in list) {
      if (item is! Map) continue;
      final id = (item['id'] ?? item['_id'])?.toString();
      if (id == null || id.isEmpty) continue;
      options.add(BannerTargetOption(id: id, name: _extractName(item)));
    }
    return options;
  }

  String _extractName(Map item) {
    final raw = item['name'] ?? item['content'] ?? item['slug'];
    if (raw is String && raw.trim().isNotEmpty) return raw;
    if (raw is Map) {
      final en = raw['en'];
      if (en is Map && en['name'] is String) return en['name'] as String;
      if (raw['name'] is String) return raw['name'] as String;
    }
    return item['slug']?.toString() ?? 'Untitled';
  }
}
