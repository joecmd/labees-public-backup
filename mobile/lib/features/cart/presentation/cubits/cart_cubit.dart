import 'dart:async';

import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:labees/core/services/fashion_interaction_service.dart';
import 'package:labees/features/cart/data/models/update_cart_item_request_model.dart';
import 'package:labees/features/cart/domain/usecases/add_to_cart_usecase.dart';
import 'package:labees/features/cart/domain/usecases/get_cart_usecase.dart';
import 'package:labees/features/cart/domain/usecases/remove_cart_item_usecase.dart';
import 'package:labees/features/cart/domain/usecases/update_cart_item_usecase.dart';
import 'package:labees/features/cart/presentation/cubits/cart_state.dart';

class CartCubit extends SafeCubit<CartState> {
  final GetCartUsecase getCartUsecase;
  final AddToCartUsecase addToCartUsecase;
  final UpdateCartItemUsecase updateCartItemUsecase;
  final RemoveCartItemUsecase removeCartItemUsecase;

  CartCubit(
    this.getCartUsecase,
    this.addToCartUsecase,
    this.updateCartItemUsecase,
    this.removeCartItemUsecase,
  ) : super(const CartState.initial());

  void getCart() async {
    emit(const CartState.loading());
    final result = await getCartUsecase.call();

    result.fold(
      (error) => emit(
        CartState.error(error.apiErrorModel.errorMessage ?? 'Unknown error'),
      ),
      (data) {
        emit(CartState.loaded(data));
      },
    );
  }

  void updateCartItem({required String itemId, required int quantity}) async {
    emit(CartState.itemUpdating(itemId));
    final result = await updateCartItemUsecase.call(
      itemId,
      UpdateCartItemRequestModel(quantity: quantity),
    );

    result.fold(
      (error) => emit(
        CartState.itemUpdateError(
          itemId: itemId,
          message: error.apiErrorModel.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) {
        final updatedItem = data.data?.item;
        if (updatedItem == null) {
          emit(
            CartState.itemUpdateError(
              itemId: itemId,
              message: 'The cart item could not be refreshed',
            ),
          );
          return;
        }
        emit(
          CartState.itemUpdateSuccess(itemId: itemId, updatedItem: updatedItem),
        );
      },
    );
  }

  void removeCartItem({required String itemId}) async {
    emit(CartState.itemRemoving(itemId));
    final result = await removeCartItemUsecase.call(itemId);

    result.fold(
      (error) => emit(
        CartState.itemRemoveError(
          itemId: itemId,
          message: error.apiErrorModel.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) {
        emit(CartState.itemRemoveSuccess(itemId: itemId));
        unawaited(
          FashionInteractionService.instance.track(
            'remove_from_cart',
            sourceSurface: 'cart',
          ),
        );
        // Refresh cart after removing item
        getCart();
      },
    );
  }
}
