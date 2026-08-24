import 'package:dio/dio.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:labees/features/brands/data/apis/brands_api_constants.dart';
import 'package:labees/features/brands/data/models/all_brands_response_model.dart';
import 'package:labees/features/brands/data/models/brand_categories_response_model.dart';
import 'package:labees/features/brands/data/models/brand_category_products_response_model.dart';
import 'package:labees/features/brands/data/models/brand_products_response_model.dart';
import 'package:retrofit/retrofit.dart';

part 'brands_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class BrandsApiService {
  factory BrandsApiService(Dio dio, {String baseUrl}) = _BrandsApiService;

  @GET(BrandsApiConstants.getAllBrandsEndpoint)
  Future<AllBrandsResponseModel> getAllBrands(
    @Query("page") int page,
    @Query("limit") int limit,
    @Query("categoryIds") String? categoryIds,
    @Query("search") String? search,
    @Query("sort") String? sort,
  );

  @GET(BrandsApiConstants.getBrandProductsEndpoint)
  Future<BrandProductsResponseModel> getBrandProducts(
    @Path("id") String brandId,
    @Query("categoryId") String? categoryId,
  );

  @GET(BrandsApiConstants.getBrandCategoriesEndpoint)
  Future<BrandCategoriesResponseModel> getBrandCategories(
    @Path("id") String brandId,
  );

  @GET(BrandsApiConstants.getBrandCategoryProductsEndpoint)
  Future<BrandCategoryProductsResponseModel> getBrandCategoryProducts(
    @Path("id") String categoryId,
  );
}
