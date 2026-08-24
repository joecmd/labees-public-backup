# Contract: Favorites API

**Feature**: `001-integrate-apis`

---

## FavoritesApiService (favorite feature — lists only)

**File**: `lib/features/favorite/data/apis/favorites_api_service.dart`

```dart
@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class FavoritesApiService {
  factory FavoritesApiService(Dio dio) = _FavoritesApiService;

  @GET(FavoritesApiConstants.getFavoriteProducts)
  Future<FavoriteProductsResponseModel> getFavoriteProducts(
    @Query('page') int page,
    @Query('limit') int limit,
  );

  @POST(FavoritesApiConstants.addFavoriteProduct)
  Future<void> addProductToFavorites(
    @Path('productId') String productId,
  );

  @DELETE(FavoritesApiConstants.removeFavoriteProduct)
  Future<void> removeProductFromFavorites(
    @Path('productId') String productId,
  );

  @GET(FavoritesApiConstants.getFollowedBrands)
  Future<FollowedBrandsResponseModel> getFollowedBrands(
    @Query('page') int page,
    @Query('limit') int limit,
  );

  @POST(FavoritesApiConstants.followBrand)
  Future<void> followBrand(
    @Path('brandId') String brandId,
  );

  @DELETE(FavoritesApiConstants.unfollowBrand)
  Future<void> unfollowBrand(
    @Path('brandId') String brandId,
  );
}
```

**Constants** (`lib/features/favorite/data/apis/favorites_api_constants.dart`):
```dart
class FavoritesApiConstants {
  static const String getFavoriteProducts  = '/users/favorites/products';
  static const String addFavoriteProduct   = '/users/favorites/products/{productId}';
  static const String removeFavoriteProduct = '/users/favorites/products/{productId}';
  static const String getFollowedBrands    = '/users/follows/brands';
  static const String followBrand          = '/users/follows/brands/{brandId}';
  static const String unfollowBrand        = '/users/follows/brands/{brandId}';
}
```

**Repository Interface** (`lib/features/favorite/domain/repos/favorites_repo.dart`):
```dart
abstract class FavoritesRepo {
  Future<Either<ApiErrorModel, FavoriteProductsResponseModel>> getFavoriteProducts({required int page, required int limit});
  Future<Either<ApiErrorModel, void>> addProductToFavorites(String productId);
  Future<Either<ApiErrorModel, void>> removeProductFromFavorites(String productId);
  Future<Either<ApiErrorModel, FollowedBrandsResponseModel>> getFollowedBrands({required int page, required int limit});
  Future<Either<ApiErrorModel, void>> followBrand(String brandId);
  Future<Either<ApiErrorModel, void>> unfollowBrand(String brandId);
}
```

---

## ProductToggleFavoriteApiService (product feature — action only)

**File**: `lib/features/product/data/apis/product_favorite_api_service.dart`

```dart
@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class ProductFavoriteApiService {
  factory ProductFavoriteApiService(Dio dio) = _ProductFavoriteApiService;

  @POST(ProductFavoriteApiConstants.addToFavorites)
  Future<ToggleFavoriteResponseModel> addToFavorites(
    @Path('productId') String productId,
  );

  @DELETE(ProductFavoriteApiConstants.removeFromFavorites)
  Future<ToggleFavoriteResponseModel> removeFromFavorites(
    @Path('productId') String productId,
  );
}
```

**Constants** (`lib/features/product/data/apis/product_favorite_api_constants.dart`):
```dart
class ProductFavoriteApiConstants {
  static const String addToFavorites     = '/users/favorites/products/{productId}';
  static const String removeFromFavorites = '/users/favorites/products/{productId}';
}
```

---

## BrandsFollowApiService (brands feature — action only)

**File**: `lib/features/brands/data/apis/brands_follow_api_service.dart`

```dart
@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class BrandsFollowApiService {
  factory BrandsFollowApiService(Dio dio) = _BrandsFollowApiService;

  @POST(BrandsFollowApiConstants.followBrand)
  Future<FollowBrandResponseModel> followBrand(
    @Path('brandId') String brandId,
  );

  @DELETE(BrandsFollowApiConstants.unfollowBrand)
  Future<FollowBrandResponseModel> unfollowBrand(
    @Path('brandId') String brandId,
  );
}
```

**Constants** (`lib/features/brands/data/apis/brands_follow_api_constants.dart`):
```dart
class BrandsFollowApiConstants {
  static const String followBrand   = '/users/follows/brands/{brandId}';
  static const String unfollowBrand = '/users/follows/brands/{brandId}';
}
```
