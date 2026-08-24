import 'package:dio/dio.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:retrofit/retrofit.dart';
import 'package:labees/features/favorite/data/apis/favorites_api_constants.dart';
import 'package:labees/features/favorite/data/models/favorite_products_response_model.dart';
import 'package:labees/features/favorite/data/models/followed_brands_response_model.dart';
import 'package:labees/features/favorite/data/models/favorite_action_response_model.dart';

part 'favorites_api_service.g.dart';

// Generated REST API service for Favorites endpoints
// Part of Phase 6 — User Story 3: View & Manage Favorite Products (T057)

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class FavoritesApiService {
  factory FavoritesApiService(Dio dio, {String? baseUrl}) =
      _FavoritesApiService;

  @GET(FavoritesApiConstants.getFavoriteProducts)
  Future<FavoriteProductsResponseModel> getFavoriteProducts({
    @Query('page') int page = 1,
    @Query('limit') int limit = 10,
  });

  @POST(FavoritesApiConstants.addProductToFavorites)
  Future<FavoriteActionResponseModel> addProductToFavorites(
    @Path('productId') String productId,
  );

  @DELETE('${FavoritesApiConstants.removeProductFromFavorites}/{productId}')
  Future<FavoriteActionResponseModel> removeProductFromFavorites(
    @Path('productId') String productId,
  );

  @GET(FavoritesApiConstants.getFollowedBrands)
  Future<FollowedBrandsResponseModel> getFollowedBrands({
    @Query('page') int page = 1,
    @Query('limit') int limit = 10,
  });

  @POST(FavoritesApiConstants.followBrand)
  Future<FavoriteActionResponseModel> followBrand(
    @Path('brandId') String brandId,
  );

  @DELETE('${FavoritesApiConstants.unfollowBrand}/{brandId}')
  Future<FavoriteActionResponseModel> unfollowBrand(
    @Path('brandId') String brandId,
  );
}
