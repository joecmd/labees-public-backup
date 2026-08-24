import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/brands/data/models/all_brands_request_model.dart';
import 'package:labees/features/brands/data/models/all_brands_response_model.dart';
import 'package:labees/features/brands/domain/repos/brands_repo.dart';

class GetAllBrandsUsecase {
  final BrandsRepo brandsRepo;

  GetAllBrandsUsecase(this.brandsRepo);

  Future<Either<ApiErrorHandler, AllBrandsResponseModel>> call(
      AllBrandsRequestModel allBrandsRequest) {
    return brandsRepo.getAllBrands(allBrandsRequest);
  }
}