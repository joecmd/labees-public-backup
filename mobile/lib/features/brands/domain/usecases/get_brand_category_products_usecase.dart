import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/brands/data/models/brand_category_products_request_model.dart';
import 'package:labees/features/brands/data/models/brand_category_products_response_model.dart';
import 'package:labees/features/brands/domain/repos/brands_repo.dart';

class GetBrandCategoryProductsUsecase {
  final BrandsRepo brandsRepo;

  GetBrandCategoryProductsUsecase(this.brandsRepo);

  Future<Either<ApiErrorHandler, BrandCategoryProductsResponseModel>> call(
    BrandCategoryProductsRequestModel request,
  ) {
    return brandsRepo.getBrandCategoryProducts(request);
  }
}