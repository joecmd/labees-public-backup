import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/brands/data/apis/brands_api_service.dart';
import 'package:labees/features/brands/data/models/all_brands_request_model.dart';
import 'package:labees/features/brands/data/models/all_brands_response_model.dart';
import 'package:labees/features/brands/data/models/brand_categories_request_model.dart';
import 'package:labees/features/brands/data/models/brand_categories_response_model.dart';
import 'package:labees/features/brands/data/models/brand_category_products_request_model.dart';
import 'package:labees/features/brands/data/models/brand_category_products_response_model.dart';
import 'package:labees/features/brands/data/models/brand_products_request_model.dart';
import 'package:labees/features/brands/data/models/brand_products_response_model.dart';
import 'package:labees/features/brands/domain/repos/brands_repo.dart';

class BrandsRepoImpl implements BrandsRepo {
  final BrandsApiService brandsApiService;

  BrandsRepoImpl(this.brandsApiService);

  @override
  Future<Either<ApiErrorHandler, AllBrandsResponseModel>> getAllBrands(
    AllBrandsRequestModel allBrandsRequest,
  ) async {
    try {
      final response = await brandsApiService.getAllBrands(
        allBrandsRequest.page,
        allBrandsRequest.limit,
        allBrandsRequest.categoryIds?.join(',') ?? "",
        allBrandsRequest.search,
        sortByToJson(allBrandsRequest.sort),
      );
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<Either<ApiErrorHandler, BrandProductsResponseModel>> getBrandProducts(
    BrandProductsRequestModel brandProductsRequest,
  ) async {
    // try {
    final response = await brandsApiService.getBrandProducts(
      brandProductsRequest.brandId,
      brandProductsRequest.categoryId,
    );
    return Right(response);
    // } catch (e) {
    //   return Left(ApiErrorHandler.handle(e));
    // }
  }

  @override
  Future<Either<ApiErrorHandler, BrandCategoriesResponseModel>>
  getBrandCategories(BrandCategoriesRequestModel brandCategoriesRequest) async {
    try {
      final response = await brandsApiService.getBrandCategories(
        brandCategoriesRequest.brandId,
      );
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<Either<ApiErrorHandler, BrandCategoryProductsResponseModel>>
  getBrandCategoryProducts(
    BrandCategoryProductsRequestModel brandCategoryProductsRequest,
  ) async {
    try {
      final response = await brandsApiService.getBrandCategoryProducts(
        brandCategoryProductsRequest.categoryId,
      );
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
