import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees/features/cart/data/models/cart_item_model.dart';
import 'package:labees/features/cart/data/models/get_cart_response_model.dart';

part 'cart_state.freezed.dart';

@freezed
class CartState with _$CartState {
  const factory CartState.initial() = _Initial;

  // Get cart states
  const factory CartState.loading() = CartLoading;
  const factory CartState.loaded(GetCartResponseModel cart) = CartLoaded;
  const factory CartState.error(String message) = CartError;

  // Add item states
  const factory CartState.itemAdding() = CartItemAdding;
  const factory CartState.itemAddSuccess() = CartItemAddSuccess;
  const factory CartState.itemAddError(String message) = CartItemAddError;

  // Update item states
  const factory CartState.itemUpdating(String itemId) = CartItemUpdating;
  const factory CartState.itemUpdateSuccess({
    required String itemId,
    required CartItemModel updatedItem,
  }) = CartItemUpdateSuccess;
  const factory CartState.itemUpdateError({
    required String itemId,
    required String message,
  }) = CartItemUpdateError;

  // Remove item states
  const factory CartState.itemRemoving(String itemId) = CartItemRemoving;
  const factory CartState.itemRemoveSuccess({required String itemId}) =
      CartItemRemoveSuccess;
  const factory CartState.itemRemoveError({
    required String itemId,
    required String message,
  }) = CartItemRemoveError;
}
