import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/brands/data/models/all_brands_request_model.dart';
import 'package:labees/features/brands/data/models/all_brands_response_model.dart';
import 'package:labees/features/brands/data/models/brand_categories_request_model.dart';
import 'package:labees/features/brands/data/models/brand_categories_response_model.dart';
import 'package:labees/features/brands/data/models/brand_category_products_request_model.dart';
import 'package:labees/features/brands/data/models/brand_category_products_response_model.dart';
import 'package:labees/features/brands/data/models/brand_products_request_model.dart';
import 'package:labees/features/brands/data/models/brand_products_response_model.dart';

abstract class BrandsRepo {
  Future<Either<ApiErrorHandler, AllBrandsResponseModel>> getAllBrands(AllBrandsRequestModel allBrandsRequest);
  Future<Either<ApiErrorHandler, BrandProductsResponseModel>> getBrandProducts(BrandProductsRequestModel brandProductsRequest);
  Future<Either<ApiErrorHandler, BrandCategoriesResponseModel>> getBrandCategories(BrandCategoriesRequestModel brandCategoriesRequest);
  Future<Either<ApiErrorHandler, BrandCategoryProductsResponseModel>> getBrandCategoryProducts(BrandCategoryProductsRequestModel brandCategoryProductsRequest);
}