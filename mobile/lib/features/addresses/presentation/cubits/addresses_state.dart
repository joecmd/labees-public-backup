import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/models/address_model.dart';

part 'addresses_state.freezed.dart';

enum AddressMutationType { create, update, delete }

@freezed
class AddressesState with _$AddressesState {
  const factory AddressesState.initial() = AddressesInitial;
  const factory AddressesState.loading() = AddressesLoading;
  const factory AddressesState.loaded(List<AddressModel> addresses) =
      AddressesLoaded;
  const factory AddressesState.loadError(String message) = AddressesLoadError;
  const factory AddressesState.mutating(AddressMutationType type) =
      AddressMutating;
  const factory AddressesState.mutationSucceeded(AddressMutationType type) =
      AddressMutationSucceeded;
  const factory AddressesState.mutationFailed(String message) =
      AddressMutationFailed;
}
