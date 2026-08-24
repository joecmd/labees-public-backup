import 'package:dartz/dartz.dart';
import 'package:cross_file/cross_file.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/core/network/upload_api_service.dart';
import 'package:labees_dashboard/core/network/upload_multipart_helper.dart';
import 'package:labees_dashboard/features/home_sections/data/apis/home_sections_api_service.dart';
import 'package:labees_dashboard/features/home_sections/data/models/home_section_model.dart';
import 'package:labees_dashboard/features/home_sections/data/models/home_section_request_model.dart';

class HomeSectionsRepo {
  HomeSectionsRepo(this._api, this._uploadApiService);

  final HomeSectionsApiService _api;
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

  Future<Either<ApiErrorHandler, List<HomeSectionModel>>> fetchEntries() async {
    try {
      final response = await _api.getEntries();
      return Right(response.entries);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> createEntry(
    HomeSectionRequestModel request,
  ) async {
    try {
      await _api.createEntry(request);
      return const Right(unit);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> updateEntry(
    String id,
    HomeSectionRequestModel request,
  ) async {
    try {
      await _api.updateEntry(id, request);
      return const Right(unit);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> deleteEntry(String id) async {
    try {
      await _api.deleteEntry(id);
      return const Right(unit);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> toggleEntry(
    String id,
    bool isActive,
  ) async {
    try {
      await _api.toggleEntry(id, {'isActive': isActive});
      return const Right(unit);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> reorderEntries(
    List<HomeSectionModel> entries,
  ) async {
    try {
      await _api.reorderEntries({
        'items': [
          for (var index = 0; index < entries.length; index++)
            {'id': entries[index].id, 'order': index},
        ],
      });
      return const Right(unit);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, List<HomeSectionTargetOption>>> fetchOptions(
    String section, {
    String? search,
  }) async {
    try {
      final response = section == 'popularBrands'
          ? await _api.listBrands(search: search)
          : await _api.listProducts(search: search);
      final listKey = section == 'popularBrands' ? 'brands' : 'products';
      return Right(_parseOptions(response.data, listKey));
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  List<HomeSectionTargetOption> _parseOptions(dynamic body, String listKey) {
    if (body is! Map || body['data'] is! Map) return const [];
    final rawItems = (body['data'] as Map)[listKey];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map>()
        .map((item) {
          final images = item['imagePaths'];
          final imageUrl =
              item['logoUrl'] ??
              item['imageUrl'] ??
              item['coverUrl'] ??
              (images is List && images.isNotEmpty ? images.first : null);
          return HomeSectionTargetOption(
            id: (item['id'] ?? item['_id'] ?? '').toString(),
            name: _extractName(item),
            imageUrl: imageUrl?.toString() ?? '',
          );
        })
        .where((option) => option.id.isNotEmpty)
        .toList();
  }

  String _extractName(Map item) {
    final raw = item['name'] ?? item['content'];
    if (raw is String && raw.trim().isNotEmpty) return raw;
    if (raw is Map) {
      if (raw['name'] is String) return raw['name'] as String;
      final en = raw['en'];
      if (en is Map && en['name'] is String) return en['name'] as String;
      final ar = raw['ar'];
      if (ar is Map && ar['name'] is String) return ar['name'] as String;
    }
    return item['slug']?.toString() ?? '';
  }
}
