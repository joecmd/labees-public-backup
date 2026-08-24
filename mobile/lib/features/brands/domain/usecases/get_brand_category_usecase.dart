
import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/brands/data/models/brand_categories_request_model.dart';
import 'package:labees/features/brands/data/models/brand_categories_response_model.dart';
import 'package:labees/features/brands/domain/repos/brands_repo.dart';

class GetBrandCategoryUsecase {
  final BrandsRepo brandsRepo;

  GetBrandCategoryUsecase(this.brandsRepo);

  Future<Either<ApiErrorHandler, BrandCategoriesResponseModel>> call(
      BrandCategoriesRequestModel brandCategoriesRequest) {
    return brandsRepo.getBrandCategories(brandCategoriesRequest);
  }
}