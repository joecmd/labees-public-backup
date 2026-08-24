// Generated constants for Favorites API endpoints
// Part of Phase 6 — User Story 3: View & Manage Favorite Products (T056)

class FavoritesApiConstants {
  // Base paths
  static const String basePath = '/users/favorites';
  static const String brandsBasePath = '/users/follows/brands';

  // Product endpoints
  static const String getFavoriteProducts = '$basePath/products';
  static const String addProductToFavorites = '$basePath/products/{productId}';
  static const String removeProductFromFavorites = '$basePath/products';

  // Brand endpoints (wired in US4)
  static const String getFollowedBrands = brandsBasePath;
  static const String followBrand = '$brandsBasePath/{brandId}';
  static const String unfollowBrand = brandsBasePath;
}
