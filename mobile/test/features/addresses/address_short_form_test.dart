import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:labees/features/addresses/data/models/address_model.dart';
import 'package:labees/features/addresses/data/models/address_mutation_response_model.dart';
import 'package:labees/features/addresses/data/models/coordinates_model.dart';
import 'package:labees/features/addresses/data/models/create_address_request_model.dart';
import 'package:labees/features/addresses/data/models/update_address_request_model.dart';
import 'package:labees/features/checkout/domain/mappers/address_to_shipping_address_mapper.dart';

void main() {
  group('short address wire models', () {
    test('create omits removed and empty optional fields', () {
      final request = CreateAddressRequestModel(
        isDefault: false,
        coordinates: CoordinatesModel(lat: 25.2854, lng: 51.5310),
        label: 'Home',
        phone: '66551889',
      );

      final json =
          jsonDecode(jsonEncode(request.toJson())) as Map<String, dynamic>;

      expect(json['label'], 'Home');
      expect(json['phone'], '66551889');
      expect(json['coordinates'], {'lat': 25.2854, 'lng': 51.531});
      expect(json.keys, isNot(contains('city')));
      expect(json.keys, isNot(contains('street')));
      expect(json.keys, isNot(contains('buildingNumber')));
      expect(json.keys, isNot(contains('zone')));
      expect(json.keys, isNot(contains('area')));
      expect(json.keys, isNot(contains('fullName')));
      expect(json.keys, isNot(contains('directions')));
    });

    test(
      'update sends explicit null clears but omits hidden legacy fields',
      () {
        final request = UpdateAddressRequestModel(
          buildingNumber: null,
          floor: null,
          directions: null,
          label: 'Work',
          phone: '66551889',
        );

        final json = request.toJson();

        expect(json, containsPair('buildingNumber', null));
        expect(json, containsPair('floor', null));
        expect(json, containsPair('directions', null));
        expect(json.keys, isNot(contains('city')));
        expect(json.keys, isNot(contains('street')));
        expect(json.keys, isNot(contains('zone')));
        expect(json.keys, isNot(contains('area')));
        expect(json.keys, isNot(contains('fullName')));
      },
    );

    test('mutation response unwraps data.address', () {
      final response = AddressMutationResponseModel.fromJson({
        'success': true,
        'data': {
          'address': {'id': 'address-1', 'label': 'Home', 'phone': '66551889'},
        },
      });

      expect(response.success, isTrue);
      expect(response.data?.address?.id, 'address-1');
      expect(response.data?.address?.label, 'Home');
    });
  });

  group('address to shipping mapper', () {
    test('builds a complete short-address checkout snapshot', () {
      final shipping = mapAddressToShippingAddress(
        AddressModel(
          fullName: 'Old receiver',
          street: 'Legacy Street',
          city: null,
          buildingNumber: '12A',
          floor: '4',
          coordinates: CoordinatesModel(lat: 25.3, lng: 51.5),
          zone: 'West Bay',
          label: 'Home',
          directions: 'Blue door',
          phone: '66551889',
        ),
        accountFullName: 'Account Name',
        fallbackPhone: '77777777',
      );

      expect(shipping.fullName, 'Account Name');
      expect(shipping.phone, '66551889');
      expect(shipping.city, 'Doha');
      expect(shipping.country, 'QA');
      expect(shipping.postalCode, '00000');
      expect(shipping.street, contains('Home'));
      expect(shipping.street, contains('Legacy Street'));
      expect(shipping.street, contains('12A'));
      expect(shipping.street, contains('4'));
      expect(shipping.street, isNot(contains('Blue door')));
      expect(shipping.buildingNumber, '12A');
      expect(shipping.floor, '4');
      expect(shipping.label, 'Home');
      expect(shipping.landmarks, 'Blue door');
      expect(shipping.zone, 'West Bay');
    });

    test('requires delivery coordinates', () {
      expect(
        () => mapAddressToShippingAddress(
          AddressModel(label: 'Home', phone: '66551889'),
          accountFullName: 'Account Name',
          fallbackPhone: '77777777',
        ),
        throwsA(isA<ShippingAddressMappingException>()),
      );
    });

    test('uses coordinates when legacy and short street parts are empty', () {
      final shipping = mapAddressToShippingAddress(
        AddressModel(
          coordinates: CoordinatesModel(lat: 25.3, lng: 51.5),
          phone: '66551889',
        ),
        accountFullName: 'Account Name',
        fallbackPhone: '77777777',
      );

      expect(shipping.street, '25.3,51.5');
    });

    test('bounds street summary while retaining full notes as landmarks', () {
      final notes = List.filled(300, 'ن').join();
      final shipping = mapAddressToShippingAddress(
        AddressModel(
          street: List.filled(200, 'S').join(),
          buildingNumber: '12345678901234567890',
          floor: '1234567890',
          coordinates: CoordinatesModel(lat: 25.3, lng: 51.5),
          label: List.filled(50, 'H').join(),
          directions: notes,
          phone: '66551889',
        ),
        accountFullName: 'Account Name',
        fallbackPhone: '77777777',
      );

      expect(shipping.street!.length, lessThanOrEqualTo(200));
      expect(shipping.landmarks, notes);
    });
  });
}
