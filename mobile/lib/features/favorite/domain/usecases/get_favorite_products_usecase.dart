import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/favorite/data/models/favorite_products_response_model.dart';
import 'package:labees/features/favorite/domain/repos/favorites_repo.dart';

// Use case for fetching favorite products with pagination
// Part of Phase 6 — User Story 3: View & Manage Favorite Products (T062)

class GetFavoriteProductsUsecase {
  final FavoritesRepo _repo;

  const GetFavoriteProductsUsecase(this._repo);

  Future<Either<ApiErrorModel, FavoriteProductsResponseModel>> call({
    required int page,
    required int limit,
  }) => _repo.getFavoriteProducts(page: page, limit: limit);
}
