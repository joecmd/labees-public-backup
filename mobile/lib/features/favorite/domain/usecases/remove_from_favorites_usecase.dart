import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/favorite/domain/repos/favorites_repo.dart';

// Use case for removing a product from favorites
// Part of Phase 6 — User Story 3: View & Manage Favorite Products (T073)

class RemoveFromFavoritesUsecase {
  final FavoritesRepo _repo;

  const RemoveFromFavoritesUsecase(this._repo);

  Future<Either<ApiErrorModel, void>> call(String productId) =>
      _repo.removeProductFromFavorites(productId);
}
