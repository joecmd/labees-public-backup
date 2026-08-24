import 'package:cross_file/cross_file.dart';
import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/core/network/upload_api_service.dart';
import 'package:labees_dashboard/core/network/upload_multipart_helper.dart';
import 'package:labees_dashboard/features/store/data/apis/store_api_service.dart';
import 'package:labees_dashboard/features/store/data/models/brand_category_model.dart';
import 'package:labees_dashboard/features/store/data/models/brand_payout_details_model.dart';
import 'package:labees_dashboard/features/store/data/models/update_brand_request_model.dart';
import 'package:labees_dashboard/features/vendor/data/models/brand_model.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class StoreRepoImpl {
  final StoreApiService _apiService;
  final UploadApiService _uploadApiService;

  StoreRepoImpl(this._apiService, this._uploadApiService);

  Future<Either<ApiErrorHandler, List<BrandCategoryModel>>> getBrandCategories(
    String brandId,
  ) async {
    try {
      final response = await _apiService.getBrandCategories(brandId);
      return Right(response.data?.categories ?? []);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, bool>> updateBrand(
    String brandId,
    UpdateBrandRequestModel request,
  ) async {
    try {
      final response = await _apiService.updateBrand(brandId, request);
      return Right(response.success ?? true);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, String>> uploadImage(XFile image) async {
    try {
      final response = await _uploadApiService.uploadImage(
        await multipartFromXFile(image),
      );
      return Right(response.url);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, BrandPayoutDetailsModel?>>
  getPayoutDetails() async {
    try {
      final response = await _apiService.getPayoutDetails();
      return Right(response.data);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, BrandPayoutDetailsModel>> updatePayoutDetails({
    required String bankName,
    required String accountName,
    String? iban,
    String? fawranNumber,
  }) async {
    try {
      final response = await _apiService.updatePayoutDetails({
        'bankName': bankName.trim(),
        'accountName': accountName.trim(),
        if (iban?.trim().isNotEmpty ?? false) 'iban': iban!.trim(),
        if (fawranNumber?.trim().isNotEmpty ?? false)
          'fawranNumber': fawranNumber!.trim(),
      });
      return Right(response.data!);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, BrandModel>> getBrand(String brandId) async {
    try {
      final response = await _apiService.getBrand(brandId, localized: false);
      final brand = response.data?.brand;
      if (brand == null) {
        return Left(ApiErrorHandler.handle(Exception('Brand not found')));
      }
      return Right(brand);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }
}
