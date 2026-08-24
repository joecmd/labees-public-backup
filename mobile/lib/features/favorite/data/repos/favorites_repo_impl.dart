import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/favorite/data/apis/favorites_api_service.dart';
import 'package:labees/features/favorite/data/models/favorite_products_response_model.dart';
import 'package:labees/features/favorite/domain/repos/favorites_repo.dart';

// Repository implementation for favorites/follows feature
// Part of Phase 6 — User Story 3: View & Manage Favorite Products (T061)
// Extended in Phase 7 - User Story 4: View & Manage Followed Brands

class FavoritesRepoImpl implements FavoritesRepo {
  final FavoritesApiService _apiService;

  const FavoritesRepoImpl(this._apiService);

  @override
  Future<Either<ApiErrorModel, FavoriteProductsResponseModel>>
  getFavoriteProducts({required int page, required int limit}) async {
    try {
      final response = await _apiService.getFavoriteProducts(
        page: page,
        limit: limit,
      );
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, void>> addProductToFavorites(
    String productId,
  ) async {
    try {
      await _apiService.addProductToFavorites(productId);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, void>> removeProductFromFavorites(
    String productId,
  ) async {
    try {
      await _apiService.removeProductFromFavorites(productId);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, dynamic>> getFollowedBrands({
    required int page,
    required int limit,
  }) async {
    try {
      final response = await _apiService.getFollowedBrands(
        page: page,
        limit: limit,
      );
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, void>> followBrand(String brandId) async {
    try {
      await _apiService.followBrand(brandId);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, void>> unfollowBrand(String brandId) async {
    try {
      await _apiService.unfollowBrand(brandId);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }
}
