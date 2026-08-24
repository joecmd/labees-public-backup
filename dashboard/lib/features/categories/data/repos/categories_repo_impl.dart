import 'package:dartz/dartz.dart';
import 'package:cross_file/cross_file.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/core/network/upload_api_service.dart';
import 'package:labees_dashboard/core/network/upload_multipart_helper.dart';
import 'package:labees_dashboard/features/categories/data/apis/categories_api_service.dart';
import 'package:labees_dashboard/features/categories/data/models/category_model.dart';
import 'package:labees_dashboard/features/categories/data/models/category_request_model.dart';

class CategoriesRepoImpl {
  final CategoriesApiService _apiService;

  CategoriesRepoImpl(this._apiService, this._uploadApiService);

  final UploadApiService _uploadApiService;

  Future<Either<ApiErrorHandler, String>> uploadImage(XFile image) async {
    try {
      final response = await _uploadApiService.uploadImage(
        await multipartFromXFile(image),
      );
      return Right(response.url);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, CategoriesListData>> fetchCategories({
    int? page,
    int? limit,
  }) async {
    try {
      // localized: false → bilingual `content` object so the management screen
      // can show + edit both languages (other consumers keep the default).
      final response = await _apiService.getCategories(
        page: page,
        limit: limit,
        localized: false,
      );
      return Right(response.data ?? const CategoriesListData());
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  /// Returns all level-0 (main) categories — used for store sections and
  /// the product Collection selector.
  Future<Either<ApiErrorHandler, List<CategoryModel>>>
  fetchMainCategories() async {
    try {
      final response = await _apiService.getCategories(level: 0);
      return Right(response.data?.categories ?? []);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  /// Returns subcategories whose parent is [parentId] — used to populate
  /// the product Category dropdown after a Collection is chosen. A high [limit]
  /// is requested so the full list loads (the default page can otherwise omit
  /// the product's already-selected subcategory in edit mode).
  Future<Either<ApiErrorHandler, List<CategoryModel>>> fetchSubcategories(
    String parentId, {
    int limit = 1000,
  }) async {
    try {
      final response = await _apiService.getCategories(
        parent: parentId,
        level: 1,
        limit: limit,
      );
      // Defensive filter: the endpoint can echo back main categories / the
      // parent itself, so keep only genuine children of [parentId] (main
      // categories have a null or different parent).
      final children = (response.data?.categories ?? [])
          .where((c) => c.parent == parentId)
          .toList();
      return Right(children);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  /// Returns all level-1 subcategories across every collection. Each item
  /// carries its `parent` id, so callers can resolve which collection a known
  /// subcategory belongs to (used to preselect the Collection in product edit).
  Future<Either<ApiErrorHandler, List<CategoryModel>>>
  fetchAllSubcategories() async {
    try {
      final response = await _apiService.getCategories(level: 1, limit: 1000);
      return Right(response.data?.categories ?? []);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, void>> createCategory(
    CreateCategoryRequestModel body,
  ) async {
    try {
      await _apiService.createCategory(body);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, void>> updateCategory(
    String id,
    UpdateCategoryRequestModel body,
  ) async {
    try {
      await _apiService.updateCategory(id, body);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, void>> deleteCategory(String id) async {
    try {
      await _apiService.deleteCategory(id);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
