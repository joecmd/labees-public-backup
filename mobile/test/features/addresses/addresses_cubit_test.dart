import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/addresses/data/apis/addresses_api_service.dart';
import 'package:labees/features/addresses/data/models/address_model.dart';
import 'package:labees/features/addresses/data/models/address_mutation_response_model.dart';
import 'package:labees/features/addresses/data/models/all_addresses_response_model.dart';
import 'package:labees/features/addresses/data/models/coordinates_model.dart';
import 'package:labees/features/addresses/data/models/create_address_request_model.dart';
import 'package:labees/features/addresses/data/models/update_address_request_model.dart';
import 'package:labees/features/addresses/data/repos/addresses_repo.dart';
import 'package:labees/features/addresses/presentation/cubits/addresses_cubit.dart';
import 'package:labees/features/addresses/presentation/cubits/addresses_state.dart';

void main() {
  test('AddressesCubit refreshes after create, update, and delete', () async {
    final repo = _FakeAddressesRepo();
    final cubit = AddressesCubit(repo);
    addTearDown(cubit.close);

    expect(await cubit.fetchAddresses(), isTrue);
    expect(cubit.state, isA<AddressesLoaded>());

    final create = CreateAddressRequestModel(
      isDefault: false,
      coordinates: CoordinatesModel(lat: 25.3, lng: 51.5),
      label: 'Home',
      phone: '66551889',
    );
    expect(await cubit.createAddress(create), isTrue);
    expect((cubit.state as AddressesLoaded).addresses.single.label, 'Home');

    final update = UpdateAddressRequestModel(
      buildingNumber: null,
      floor: null,
      directions: null,
      label: 'Work',
      phone: '66551889',
    );
    expect(await cubit.updateAddress('address-1', update), isTrue);
    expect((cubit.state as AddressesLoaded).addresses.single.label, 'Work');

    expect(await cubit.deleteAddress('address-1'), isTrue);
    expect((cubit.state as AddressesLoaded).addresses, isEmpty);
  });

  test('AddressesCubit exposes mutation failure and returns false', () async {
    final repo = _FakeAddressesRepo()..failCreate = true;
    final cubit = AddressesCubit(repo);
    addTearDown(cubit.close);

    final succeeded = await cubit.createAddress(
      CreateAddressRequestModel(
        isDefault: false,
        coordinates: CoordinatesModel(lat: 25.3, lng: 51.5),
        label: 'Home',
        phone: '66551889',
      ),
    );

    expect(succeeded, isFalse);
    expect(cubit.state, isA<AddressMutationFailed>());
    expect(
      (cubit.state as AddressMutationFailed).message,
      LocaleKeys.profile_failedToCreateAddress,
    );
  });
}

class _FakeAddressesRepo extends AddressesRepo {
  _FakeAddressesRepo() : super(_UnusedAddressesApiService());

  final List<AddressModel> addresses = [];
  bool failCreate = false;

  @override
  Future<Either<ApiErrorHandler, List<AddressModel>>> getAllAddresses() async =>
      Right(List.unmodifiable(addresses));

  @override
  Future<Either<ApiErrorHandler, AddressModel>> createAddress(
    CreateAddressRequestModel request,
  ) async {
    if (failCreate) return Left(ApiErrorHandler.handle(Exception('failed')));
    final address = AddressModel(
      id: 'address-1',
      label: request.label,
      phone: request.phone,
      coordinates: request.coordinates,
      isDefault: request.isDefault,
    );
    addresses.add(address);
    return Right(address);
  }

  @override
  Future<Either<ApiErrorHandler, AddressModel>> updateAddress(
    String addressId,
    UpdateAddressRequestModel request,
  ) async {
    final current = addresses.single;
    final updated = AddressModel(
      id: addressId,
      label: request.label ?? current.label,
      phone: request.phone ?? current.phone,
      coordinates: request.coordinates ?? current.coordinates,
      isDefault: request.isDefault ?? current.isDefault,
      buildingNumber: request.buildingNumber,
      floor: request.floor,
      directions: request.directions,
    );
    addresses[0] = updated;
    return Right(updated);
  }

  @override
  Future<Either<ApiErrorHandler, void>> deleteAddress(String addressId) async {
    addresses.removeWhere((address) => address.id == addressId);
    return const Right(null);
  }
}

class _UnusedAddressesApiService implements AddressesApiService {
  @override
  Future<AllAddressesResponseModel> getAllAddresses() =>
      throw UnimplementedError();

  @override
  Future<AddressMutationResponseModel> createAddress(
    CreateAddressRequestModel request,
  ) => throw UnimplementedError();

  @override
  Future<AddressMutationResponseModel> updateAddress(
    String addressId,
    UpdateAddressRequestModel request,
  ) => throw UnimplementedError();

  @override
  Future<void> deleteAddress(String addressId) => throw UnimplementedError();
}
