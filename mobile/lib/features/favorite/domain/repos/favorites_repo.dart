import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/favorite/data/models/favorite_products_response_model.dart';

// Abstract repository for favorites/follows feature
// Part of Phase 6 — User Story 3: View & Manage Favorite Products (T060)
// Extended in Phase 7 - User Story 4: View & Manage Followed Brands

abstract class FavoritesRepo {
  /// Fetch paginated list of favorite products
  Future<Either<ApiErrorModel, FavoriteProductsResponseModel>>
  getFavoriteProducts({required int page, required int limit});

  /// Add a product to favorites
  Future<Either<ApiErrorModel, void>> addProductToFavorites(String productId);

  /// Remove a product from favorites
  Future<Either<ApiErrorModel, void>> removeProductFromFavorites(
    String productId,
  );

  /// Fetch paginated list of followed brands (US4)
  Future<Either<ApiErrorModel, dynamic>> getFollowedBrands({
    required int page,
    required int limit,
  });

  /// Follow a brand (US4)
  Future<Either<ApiErrorModel, void>> followBrand(String brandId);

  /// Unfollow a brand (US4)
  Future<Either<ApiErrorModel, void>> unfollowBrand(String brandId);
}
