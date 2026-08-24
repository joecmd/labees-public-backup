import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../addresses/data/models/address_model.dart';
import '../../data/models/checkout_response_model.dart';
import '../../data/models/checkout_quote_model.dart';

part 'checkout_state.freezed.dart';

@freezed
class CheckoutState with _$CheckoutState {
  const factory CheckoutState.initial() = _Initial;

  // Address states
  const factory CheckoutState.loadingAddresses() = LoadingAddresses;
  const factory CheckoutState.addressesLoaded({
    required List<AddressModel> addresses,
    AddressModel? selectedAddress,
  }) = AddressesLoaded;
  const factory CheckoutState.addressError(String message) = AddressError;

  // Address operations
  const factory CheckoutState.creatingAddress() = CreatingAddress;
  const factory CheckoutState.addressCreated(AddressModel address) =
      AddressCreated;
  const factory CheckoutState.updatingAddress() = UpdatingAddress;
  const factory CheckoutState.addressUpdated(AddressModel address) =
      AddressUpdated;
  const factory CheckoutState.deletingAddress() = DeletingAddress;
  const factory CheckoutState.addressDeleted() = AddressDeleted;

  const factory CheckoutState.quoteLoading() = QuoteLoading;
  const factory CheckoutState.quoteSuccess(CheckoutQuoteModel quote) =
      QuoteSuccess;
  const factory CheckoutState.quoteError(String message) = QuoteError;

  // Order states
  const factory CheckoutState.placingOrder() = PlacingOrder;
  const factory CheckoutState.orderPlaced(CheckoutResponseModel response) =
      OrderPlaced;
  const factory CheckoutState.orderError(
    String message, {
    required bool isPriceChanged,
  }) = OrderError;
}
