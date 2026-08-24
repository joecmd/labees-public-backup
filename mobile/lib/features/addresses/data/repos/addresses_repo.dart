import 'package:dartz/dartz.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../addresses/data/apis/addresses_api_service.dart';
import '../../../addresses/data/models/address_model.dart';
import '../../../addresses/data/models/create_address_request_model.dart';
import '../../../addresses/data/models/update_address_request_model.dart';

class AddressesRepo {
  final AddressesApiService _addressesApiService;

  AddressesRepo(this._addressesApiService);

  Future<Either<ApiErrorHandler, List<AddressModel>>> getAllAddresses() async {
    try {
      final response = await _addressesApiService.getAllAddresses();
      return Right(response.data ?? []);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, AddressModel>> createAddress(
    CreateAddressRequestModel request,
  ) async {
    try {
      final response = await _addressesApiService.createAddress(request);
      final address = response.data?.address;
      if (address == null) {
        throw const FormatException(
          'Create-address response did not include an address',
        );
      }
      return Right(address);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, AddressModel>> updateAddress(
    String addressId,
    UpdateAddressRequestModel request,
  ) async {
    try {
      final response = await _addressesApiService.updateAddress(
        addressId,
        request,
      );
      final address = response.data?.address;
      if (address == null) {
        throw const FormatException(
          'Update-address response did not include an address',
        );
      }
      return Right(address);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, void>> deleteAddress(String addressId) async {
    try {
      await _addressesApiService.deleteAddress(addressId);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
