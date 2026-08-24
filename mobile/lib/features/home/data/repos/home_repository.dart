import 'package:dartz/dartz.dart';
import 'package:labees/features/home/data/models/all_categories_response_model.dart';
import 'package:labees/features/home/data/models/all_products_request_model.dart';
import 'package:labees/features/home/data/models/banners_response_model.dart';
import 'package:labees/features/home/data/models/home_sections_response_model.dart';
import 'package:labees/features/home/data/models/search_response_model.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/home/data/apis/home_api_service.dart';
import 'package:labees/features/home/data/models/all_products_response_model.dart';

class HomeRepo {
  final HomeApiService _homeApiService;

  HomeRepo(this._homeApiService);

  Future<Either<ApiErrorHandler, SearchResponseModel>> search(
    String query,
  ) async {
    try {
      final response = await _homeApiService.search(query);
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, BannersResponseModel>> getBanners() async {
    try {
      final response = await _homeApiService.getBanners();
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, HomeSectionsResponseModel>>
  getHomeSections() async {
    try {
      final response = await _homeApiService.getHomeSections();
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, AllCategoriesResponseModel>> getCategories({
    bool? separated,
  }) async {
    try {
      final response = await _homeApiService.getCategories(separated);
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, AllProductsResponseModel>> getProducts({
    required AllProductsRequestModel requestModel,
  }) async {
    try {
      final response = await _homeApiService.getProducts(
        requestModel.page,
        requestModel.limit,
        requestModel.categoryIds?.join(',') ?? "",
      );
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
