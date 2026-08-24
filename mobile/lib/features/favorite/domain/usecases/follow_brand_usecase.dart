import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/favorite/domain/repos/favorites_repo.dart';

// Use case for following a brand
// Part of Phase 7 — User Story 4: View & Manage Followed Brands
// Located in favorite feature (following Phase 6 pattern for product favorites)

class FollowBrandUsecase {
  final FavoritesRepo _repo;

  FollowBrandUsecase(this._repo);

  Future<Either<ApiErrorModel, void>> call(String brandId) {
    return _repo.followBrand(brandId);
  }
}
