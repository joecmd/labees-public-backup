import 'package:dio/dio.dart';
import 'package:labees/features/home/data/models/all_categories_response_model.dart';
import 'package:labees/features/home/data/models/banners_response_model.dart';
import 'package:labees/features/home/data/models/home_sections_response_model.dart';
import 'package:labees/features/home/data/models/search_response_model.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:labees/features/home/data/apis/home_api_constants.dart';
import 'package:labees/features/home/data/models/all_products_response_model.dart';
import 'package:retrofit/retrofit.dart';

part 'home_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class HomeApiService {
  factory HomeApiService(Dio dio, {String baseUrl}) = _HomeApiService;

  @GET(HomeApiConstants.searchEndpoint)
  Future<SearchResponseModel> search(@Query("q") String query);

  @GET(HomeApiConstants.bannersEndpoint)
  Future<BannersResponseModel> getBanners();

  @GET(HomeApiConstants.homeSectionsEndpoint)
  Future<HomeSectionsResponseModel> getHomeSections();

  @GET(HomeApiConstants.productsEndpoint)
  Future<AllProductsResponseModel> getProducts(
    @Query("page") int page,
    @Query("limit") int limit,
    @Query("categoryIds") String? categoryIds,
  );

  @GET(HomeApiConstants.categoriesEndpoint)
  Future<AllCategoriesResponseModel> getCategories(
    @Query("separated") bool? separated,
  );
}
