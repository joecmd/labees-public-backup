import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/brands/data/models/brand_products_request_model.dart';
import 'package:labees/features/brands/data/models/brand_products_response_model.dart';
import 'package:labees/features/brands/domain/repos/brands_repo.dart';

class GetBrandProductUsecase {
  final BrandsRepo brandsRepo;

  GetBrandProductUsecase(this.brandsRepo);

  Future<Either<ApiErrorHandler, BrandProductsResponseModel>> call(
    BrandProductsRequestModel brandProductsRequest,
  ) {
    return brandsRepo.getBrandProducts(brandProductsRequest);
  }
}
