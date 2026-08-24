import 'dart:async';

import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:labees/core/services/fashion_interaction_service.dart';
import 'package:labees/features/addresses/data/repos/addresses_repo.dart';
import 'package:labees/features/orders/data/models/shipping_address_model.dart';

import '../../../../core/helpers/shared_pref_helper.dart';
import '../../../../core/localization/locale_keys.g.dart';
import '../../../../core/network/api_error_localization.dart';
import '../../../addresses/data/models/address_model.dart';
import '../../domain/mappers/address_to_shipping_address_mapper.dart';
import '../../data/models/checkout_request_model.dart';
import '../../../addresses/data/models/create_address_request_model.dart';
import '../../../addresses/data/models/update_address_request_model.dart';
import '../../domain/repos/checkout_repo.dart';
import 'checkout_state.dart';

class CheckoutCubit extends SafeCubit<CheckoutState> {
  final CheckoutRepo _checkoutRepo;
  final AddressesRepo _addressesRepo;

  // Address management
  AddressModel? _selectedAddress;
  String? _couponCode;
  bool _isPlacingOrder = false;

  CheckoutCubit(this._checkoutRepo, this._addressesRepo)
    : super(const CheckoutState.initial());

  Future<void> fetchQuote(String brandId, {String? couponCode}) async {
    emit(const CheckoutState.quoteLoading());
    final result = await _checkoutRepo.quote(brandId, couponCode: couponCode);
    result.fold(
      (error) {
        _couponCode = null;
        emit(
          CheckoutState.quoteError(
            error.apiErrorModel.errorMessage ?? 'Invalid coupon code',
          ),
        );
      },
      (quote) {
        // Retain the code for ANY coupon the backend accepted (free shipping OR
        // a discount) so it's re-sent at checkout submission.
        _couponCode = quote.couponCode;
        emit(CheckoutState.quoteSuccess(quote));
      },
    );
  }

  // Get all addresses
  Future<void> fetchAddresses() async {
    emit(const CheckoutState.loadingAddresses());

    final result = await _addressesRepo.getAllAddresses();

    result.fold(
      (error) {
        emit(
          CheckoutState.addressError(
            apiErrorMessageOr(
              error.apiErrorModel.errorMessage,
              LocaleKeys.profile_failedToLoadAddresses,
            ),
          ),
        );
      },
      (addresses) {
        // Auto-select default address or first address
        if (addresses.isNotEmpty) {
          _selectedAddress = addresses.firstWhere(
            (addr) => addr.isDefault == true,
            orElse: () => addresses.first,
          );
        } else {
          _selectedAddress = null;
        }
        emit(
          CheckoutState.addressesLoaded(
            addresses: addresses,
            selectedAddress: _selectedAddress,
          ),
        );
      },
    );
  }

  // Select an address
  void selectAddress(AddressModel address, List<AddressModel> addresses) {
    _selectedAddress = address;
    emit(
      CheckoutState.addressesLoaded(
        addresses: addresses,
        selectedAddress: _selectedAddress,
      ),
    );
  }

  // Create new address
  Future<bool> createAddress(CreateAddressRequestModel request) async {
    emit(const CheckoutState.creatingAddress());

    final result = await _addressesRepo.createAddress(request);

    return result.fold(
      (error) async {
        emit(
          CheckoutState.addressError(
            apiErrorMessageOr(
              error.apiErrorModel.errorMessage,
              LocaleKeys.profile_failedToCreateAddress,
            ),
          ),
        );
        return false;
      },
      (address) async {
        emit(CheckoutState.addressCreated(address));
        await fetchAddresses();
        return true;
      },
    );
  }

  // Update address
  Future<bool> updateAddress(
    String addressId,
    UpdateAddressRequestModel request,
  ) async {
    emit(const CheckoutState.updatingAddress());

    final result = await _addressesRepo.updateAddress(addressId, request);

    return result.fold(
      (error) async {
        emit(
          CheckoutState.addressError(
            apiErrorMessageOr(
              error.apiErrorModel.errorMessage,
              LocaleKeys.profile_failedToUpdateAddress,
            ),
          ),
        );
        return false;
      },
      (address) async {
        emit(CheckoutState.addressUpdated(address));
        await fetchAddresses();
        return true;
      },
    );
  }

  // Delete address
  Future<bool> deleteAddress(String addressId) async {
    emit(const CheckoutState.deletingAddress());

    final result = await _addressesRepo.deleteAddress(addressId);

    return result.fold(
      (error) async {
        emit(
          CheckoutState.addressError(
            apiErrorMessageOr(
              error.apiErrorModel.errorMessage,
              LocaleKeys.profile_failedToDeleteAddress,
            ),
          ),
        );
        return false;
      },
      (_) async {
        emit(const CheckoutState.addressDeleted());
        await fetchAddresses();
        return true;
      },
    );
  }

  Future<void> completeCheckout(String brandId) async {
    // A rapid double tap can arrive before Flutter rebuilds the disabled
    // button. Keep the order submission single-flight at the state boundary.
    if (_isPlacingOrder) return;
    _isPlacingOrder = true;
    try {
      await _completeCheckout(brandId);
    } catch (_) {
      emit(
        const CheckoutState.orderError(
          'Failed to complete checkout',
          isPriceChanged: false,
        ),
      );
    } finally {
      _isPlacingOrder = false;
    }
  }

  Future<void> _completeCheckout(String brandId) async {
    emit(const CheckoutState.placingOrder());
    unawaited(
      FashionInteractionService.instance.track(
        'checkout_started',
        brandId: brandId,
        sourceSurface: 'checkout',
      ),
    );

    // Check if address is selected
    if (_selectedAddress == null) {
      emit(
        const CheckoutState.orderError(
          'Please select a shipping address',
          isPriceChanged: false,
        ),
      );
      return;
    }

    late final ShippingAddressModel shippingAddress;
    try {
      shippingAddress = mapAddressToShippingAddress(
        _selectedAddress!,
        accountFullName: SharedPrefHelper.user.fullName,
        fallbackPhone: SharedPrefHelper.user.phoneNumber,
      );
    } on ShippingAddressMappingException catch (error) {
      final message = switch (error.failure) {
        ShippingAddressMappingFailure.missingCoordinates =>
          LocaleKeys.checkout_pickLocationError,
        ShippingAddressMappingFailure.missingFullName =>
          LocaleKeys.auth_fullNameErrorMessage,
        ShippingAddressMappingFailure.missingPhone =>
          LocaleKeys.auth_phoneErrorMessage,
      };
      emit(CheckoutState.orderError(message, isPriceChanged: false));
      return;
    }

    final request = CheckoutRequestModel(
      brandId: brandId,
      shippingAddress: shippingAddress,
      acceptPriceChanges: false,
      couponCode: _couponCode,
    );

    final result = await _checkoutRepo.completeCheckout(request);

    result.fold(
      (error) {
        // Check if error is due to price change
        final isPriceChanged =
            error.apiErrorModel.errorMessage?.toLowerCase().contains('price') ??
            false;
        emit(
          CheckoutState.orderError(
            error.apiErrorModel.errorMessage ?? 'Failed to complete checkout',
            isPriceChanged: isPriceChanged,
          ),
        );
      },
      (response) {
        emit(CheckoutState.orderPlaced(response));
        unawaited(
          FashionInteractionService.instance.track(
            'purchase',
            brandId: brandId,
            orderId: response.data?.order?.id,
            sourceSurface: 'checkout',
          ),
        );
      },
    );
  }
}
