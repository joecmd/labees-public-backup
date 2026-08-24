import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/addresses/data/apis/addresses_api_service.dart';
import 'package:labees/features/addresses/data/models/address_model.dart';
import 'package:labees/features/addresses/data/models/coordinates_model.dart';
import 'package:labees/features/addresses/data/repos/addresses_repo.dart';
import 'package:labees/features/checkout/data/models/checkout_order_model.dart';
import 'package:labees/features/checkout/data/models/checkout_quote_model.dart';
import 'package:labees/features/checkout/data/models/checkout_request_model.dart';
import 'package:labees/features/checkout/data/models/checkout_response_model.dart';
import 'package:labees/features/checkout/domain/repos/checkout_repo.dart';
import 'package:labees/features/checkout/presentation/cubits/checkout_cubit.dart';
import 'package:labees/features/checkout/presentation/cubits/checkout_state.dart';
import 'package:labees/features/orders/data/models/shipping_address_model.dart';

void main() {
  late AddressModel address;

  setUp(() {
    address = AddressModel(
      id: 'address-1',
      label: 'Home',
      fullName: 'Customer Name',
      phone: '+97450000000',
      city: 'Doha',
      street: 'Al Sadd Street',
      country: 'QA',
      coordinates: const CoordinatesModel(lat: 25.28, lng: 51.52),
    );
  });

  test('checkout request omits a coupon when none was applied', () {
    final request = CheckoutRequestModel(
      brandId: '507f1f77bcf86cd799439011',
      shippingAddress: ShippingAddressModel(
        fullName: 'Customer Name',
        street: 'Home, 12',
        city: 'Doha',
        postalCode: '00000',
        country: 'QA',
        phone: '66551889',
        coordinates: const CoordinatesModel(lat: 25.28, lng: 51.52),
      ),
      acceptPriceChanges: false,
    );

    expect(request.toJson(), isNot(contains('couponCode')));
  });

  test(
    'unexpected repository failures leave placingOrder with an error',
    () async {
      final cubit = CheckoutCubit(
        _ThrowingCheckoutRepo(),
        AddressesRepo(_UnusedAddressesApi()),
      );
      addTearDown(cubit.close);
      cubit.selectAddress(address, [address]);

      await cubit.completeCheckout('brand-1');

      final message = cubit.state.maybeWhen(
        orderError: (message, _) => message,
        orElse: () => null,
      );
      expect(message, 'Failed to complete checkout');
    },
  );

  test('rapid duplicate submissions invoke checkout only once', () async {
    final repo = _BlockingCheckoutRepo();
    final cubit = CheckoutCubit(repo, AddressesRepo(_UnusedAddressesApi()));
    addTearDown(cubit.close);
    cubit.selectAddress(address, [address]);

    final first = cubit.completeCheckout('brand-1');
    await Future<void>.delayed(Duration.zero);
    final second = cubit.completeCheckout('brand-1');
    expect(repo.calls, 1);

    repo.complete();
    await Future.wait([first, second]);
    expect(repo.calls, 1);
  });
}

class _UnusedAddressesApi extends Fake implements AddressesApiService {}

class _ThrowingCheckoutRepo implements CheckoutRepo {
  @override
  Future<Either<ApiErrorHandler, CheckoutResponseModel>> completeCheckout(
    CheckoutRequestModel request,
  ) async {
    throw StateError('malformed error response');
  }

  @override
  Future<Either<ApiErrorHandler, CheckoutQuoteModel>> quote(
    String brandId, {
    String? couponCode,
  }) => throw UnimplementedError();
}

class _BlockingCheckoutRepo implements CheckoutRepo {
  final _pending = Completer<Either<ApiErrorHandler, CheckoutResponseModel>>();
  int calls = 0;

  @override
  Future<Either<ApiErrorHandler, CheckoutResponseModel>> completeCheckout(
    CheckoutRequestModel request,
  ) {
    calls++;
    return _pending.future;
  }

  void complete() {
    _pending.complete(
      Right(
        CheckoutResponseModel(
          success: true,
          data: CheckoutDataModel(
            order: CheckoutOrderModel(id: 'order-1', trackingId: 'LB-1001'),
          ),
        ),
      ),
    );
  }

  @override
  Future<Either<ApiErrorHandler, CheckoutQuoteModel>> quote(
    String brandId, {
    String? couponCode,
  }) => throw UnimplementedError();
}
