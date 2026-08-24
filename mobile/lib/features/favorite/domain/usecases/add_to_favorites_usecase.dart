import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/favorite/domain/repos/favorites_repo.dart';

// Use case for adding a product to favorites
// Part of Phase 6 — User Story 3: View & Manage Favorite Products (T072)

class AddToFavoritesUsecase {
  final FavoritesRepo _repo;

  const AddToFavoritesUsecase(this._repo);

  Future<Either<ApiErrorModel, void>> call(String productId) =>
      _repo.addProductToFavorites(productId);
}
