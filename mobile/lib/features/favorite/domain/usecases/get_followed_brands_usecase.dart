import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/favorite/domain/repos/favorites_repo.dart';

// Use case for fetching followed brands with pagination
// Part of Phase 6 — User Story 3: View & Manage Favorite Products (T080)
// Note: Created in US3 phase so FavoritesCubit DI in T077 can inject it; brands list UI wired in US4

class GetFollowedBrandsUsecase {
  final FavoritesRepo _repo;

  const GetFollowedBrandsUsecase(this._repo);

  Future<Either<ApiErrorModel, dynamic>> call({
    required int page,
    required int limit,
  }) => _repo.getFollowedBrands(page: page, limit: limit);
}
