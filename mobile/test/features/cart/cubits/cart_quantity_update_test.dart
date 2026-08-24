import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/cart/data/models/add_to_cart_request_model.dart';
import 'package:labees/features/cart/data/models/add_to_cart_response_model.dart';
import 'package:labees/features/cart/data/models/cart_item_model.dart';
import 'package:labees/features/cart/data/models/cart_summary_model.dart';
import 'package:labees/features/cart/data/models/get_cart_response_model.dart';
import 'package:labees/features/cart/data/models/remove_cart_item_response_model.dart';
import 'package:labees/features/cart/data/models/update_cart_item_request_model.dart';
import 'package:labees/features/cart/data/models/update_cart_item_response_model.dart';
import 'package:labees/features/cart/domain/repos/cart_repo.dart';
import 'package:labees/features/cart/domain/usecases/add_to_cart_usecase.dart';
import 'package:labees/features/cart/domain/usecases/get_cart_usecase.dart';
import 'package:labees/features/cart/domain/usecases/remove_cart_item_usecase.dart';
import 'package:labees/features/cart/domain/usecases/update_cart_item_usecase.dart';
import 'package:labees/features/cart/presentation/cubits/cart_cubit.dart';
import 'package:labees/features/cart/presentation/cubits/cart_state.dart';
import 'package:labees/features/cart/presentation/widgets/cart_quantity_selector.dart';

class _CartRepo implements CartRepo {
  int? requestedQuantity;

  @override
  Future<Either<ApiErrorHandler, UpdateCartItemResponseModel>> updateCartItem(
    String itemId,
    UpdateCartItemRequestModel request,
  ) async {
    requestedQuantity = request.quantity;
    return Right(
      UpdateCartItemResponseModel(
        success: true,
        data: UpdateCartItemDataModel(
          item: CartItemModel(id: itemId, quantity: 2, unitPrice: 100),
          // Deliberately different: this is the whole cart, not this line.
          cartSummary: CartSummaryModel(totalItems: 9, grandTotal: 900),
        ),
      ),
    );
  }

  @override
  Future<Either<ApiErrorHandler, AddToCartResponseModel>> addToCart(
    AddToCartRequestModel request,
  ) => throw UnimplementedError();

  @override
  Future<Either<ApiErrorHandler, GetCartResponseModel>> getCart() =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorHandler, RemoveCartItemResponseModel>> removeCartItem(
    String itemId,
  ) => throw UnimplementedError();
}

void main() {
  test(
    'quantity update uses the returned line item, not cart-wide totals',
    () async {
      final repo = _CartRepo();
      final cubit = CartCubit(
        GetCartUsecase(repo),
        AddToCartUsecase(repo),
        UpdateCartItemUsecase(repo),
        RemoveCartItemUsecase(repo),
      );
      addTearDown(cubit.close);

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<CartItemUpdating>(),
          isA<CartItemUpdateSuccess>().having(
            (state) => state.updatedItem.quantity,
            'line quantity',
            2,
          ),
        ]),
      );

      cubit.updateCartItem(itemId: 'line-1', quantity: 2);
      await expectation;
      expect(repo.requestedQuantity, 2);
    },
  );

  testWidgets('rapid plus taps stay visible and send the final quantity', (
    tester,
  ) async {
    final repo = _CartRepo();
    final cubit = CartCubit(
      GetCartUsecase(repo),
      AddToCartUsecase(repo),
      UpdateCartItemUsecase(repo),
      RemoveCartItemUsecase(repo),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: BlocProvider.value(
              value: cubit,
              child: const CartQuantitySelector(
                itemId: 'line-1',
                initialQuantity: 1,
                availableStock: 10,
                inStock: true,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('3'), findsOneWidget);
    expect(repo.requestedQuantity, isNull);

    await tester.pump(const Duration(milliseconds: 300));
    expect(repo.requestedQuantity, 3);
  });
}
