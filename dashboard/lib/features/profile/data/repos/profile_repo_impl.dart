import 'package:cross_file/cross_file.dart';
import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/core/network/upload_api_service.dart';
import 'package:labees_dashboard/core/network/upload_multipart_helper.dart';
import 'package:labees_dashboard/features/profile/data/apis/profile_api_service.dart';
import 'package:labees_dashboard/features/profile/data/models/address_model.dart';
import 'package:labees_dashboard/features/profile/data/models/change_password_request_model.dart';
import 'package:labees_dashboard/features/profile/data/models/create_address_request_model.dart';
import 'package:labees_dashboard/features/profile/data/models/profile_user_model.dart';
import 'package:labees_dashboard/features/profile/data/models/update_profile_request_model.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class ProfileRepoImpl {
  final ProfileApiService _apiService;
  final UploadApiService _uploadApiService;

  ProfileRepoImpl(this._apiService, this._uploadApiService);

  Future<Either<ApiErrorHandler, ProfileUserModel>> fetchProfile() async {
    try {
      final response = await _apiService.getProfile();
      return Right(response.data!.user!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, ProfileUserModel>> updateProfile(
    UpdateProfileRequestModel request,
  ) async {
    try {
      final response = await _apiService.updateProfile(request);
      return Right(response.data!.user!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, bool>> changePassword(
    ChangePasswordRequestModel request,
  ) async {
    try {
      final response = await _apiService.changePassword(request);
      return Right(response.success ?? true);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, String>> uploadAvatar(XFile image) async {
    try {
      final response = await _uploadApiService.uploadImage(
        await multipartFromXFile(image),
      );
      return Right(response.url);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, List<AddressModel>>> getAddresses() async {
    try {
      final response = await _apiService.getAddresses();
      return Right(response.data ?? []);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, AddressModel>> createAddress(
    CreateAddressRequestModel request,
  ) async {
    try {
      final response = await _apiService.createAddress(request);
      return Right(response.data!.address!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, AddressModel>> updateAddress(
    String addressId,
    CreateAddressRequestModel request,
  ) async {
    try {
      final response = await _apiService.updateAddress(addressId, request);
      return Right(response.data!.address!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, bool>> deleteAddress(
    String addressId,
  ) async {
    try {
      await _apiService.deleteAddress(addressId);
      return const Right(true);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
