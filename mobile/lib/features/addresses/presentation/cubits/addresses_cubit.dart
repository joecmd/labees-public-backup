import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/network/api_error_localization.dart';

import '../../data/models/create_address_request_model.dart';
import '../../data/models/update_address_request_model.dart';
import '../../data/repos/addresses_repo.dart';
import 'addresses_state.dart';

class AddressesCubit extends SafeCubit<AddressesState> {
  AddressesCubit(this._addressesRepo) : super(const AddressesState.initial());

  final AddressesRepo _addressesRepo;

  Future<bool> fetchAddresses({bool showLoading = true}) async {
    if (showLoading) emit(const AddressesState.loading());

    final result = await _addressesRepo.getAllAddresses();
    return result.fold(
      (error) {
        emit(
          AddressesState.loadError(
            apiErrorMessageOr(
              error.apiErrorModel.errorMessage,
              LocaleKeys.profile_failedToLoadAddresses,
            ),
          ),
        );
        return false;
      },
      (addresses) {
        emit(AddressesState.loaded(addresses));
        return true;
      },
    );
  }

  Future<bool> createAddress(CreateAddressRequestModel request) async {
    emit(const AddressesState.mutating(AddressMutationType.create));
    final result = await _addressesRepo.createAddress(request);

    return result.fold(
      (error) async {
        emit(
          AddressesState.mutationFailed(
            apiErrorMessageOr(
              error.apiErrorModel.errorMessage,
              LocaleKeys.profile_failedToCreateAddress,
            ),
          ),
        );
        return false;
      },
      (_) async {
        emit(
          const AddressesState.mutationSucceeded(AddressMutationType.create),
        );
        await fetchAddresses(showLoading: false);
        return true;
      },
    );
  }

  Future<bool> updateAddress(
    String addressId,
    UpdateAddressRequestModel request,
  ) async {
    emit(const AddressesState.mutating(AddressMutationType.update));
    final result = await _addressesRepo.updateAddress(addressId, request);

    return result.fold(
      (error) async {
        emit(
          AddressesState.mutationFailed(
            apiErrorMessageOr(
              error.apiErrorModel.errorMessage,
              LocaleKeys.profile_failedToUpdateAddress,
            ),
          ),
        );
        return false;
      },
      (_) async {
        emit(
          const AddressesState.mutationSucceeded(AddressMutationType.update),
        );
        await fetchAddresses(showLoading: false);
        return true;
      },
    );
  }

  Future<bool> deleteAddress(String addressId) async {
    emit(const AddressesState.mutating(AddressMutationType.delete));
    final result = await _addressesRepo.deleteAddress(addressId);

    return result.fold(
      (error) async {
        emit(
          AddressesState.mutationFailed(
            apiErrorMessageOr(
              error.apiErrorModel.errorMessage,
              LocaleKeys.profile_failedToDeleteAddress,
            ),
          ),
        );
        return false;
      },
      (_) async {
        emit(
          const AddressesState.mutationSucceeded(AddressMutationType.delete),
        );
        await fetchAddresses(showLoading: false);
        return true;
      },
    );
  }
}
