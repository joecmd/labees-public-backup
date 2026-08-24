import 'package:labees/features/addresses/data/models/address_model.dart';
import 'package:labees/features/orders/data/models/shipping_address_model.dart';

enum ShippingAddressMappingFailure {
  missingCoordinates,
  missingFullName,
  missingPhone,
}

class ShippingAddressMappingException implements Exception {
  const ShippingAddressMappingException(this.failure);

  final ShippingAddressMappingFailure failure;
}

/// Builds the immutable checkout snapshot from a saved address.
///
/// The mapper is intentionally UI- and storage-agnostic so its fallbacks can be
/// tested without a widget tree or SharedPreferences.
ShippingAddressModel mapAddressToShippingAddress(
  AddressModel address, {
  required String accountFullName,
  required String fallbackPhone,
}) {
  final coordinates = address.coordinates;
  if (coordinates == null) {
    throw const ShippingAddressMappingException(
      ShippingAddressMappingFailure.missingCoordinates,
    );
  }

  // The account is the source of truth for the receiver name. Retain the
  // legacy per-address value only as a compatibility fallback.
  final fullName =
      _cleanAddressValue(accountFullName) ??
      _cleanAddressValue(address.fullName);
  if (fullName == null) {
    throw const ShippingAddressMappingException(
      ShippingAddressMappingFailure.missingFullName,
    );
  }

  final phone =
      _cleanAddressValue(address.phone) ?? _cleanAddressValue(fallbackPhone);
  if (phone == null) {
    throw const ShippingAddressMappingException(
      ShippingAddressMappingFailure.missingPhone,
    );
  }

  final label = _cleanAddressValue(address.label);
  final legacyStreet = _cleanAddressValue(address.street);
  final buildingNumber = _cleanAddressValue(address.buildingNumber);
  final floor = _cleanAddressValue(address.floor);
  final directions = _cleanAddressValue(address.directions);
  final streetParts = <String>[?label, ?legacyStreet, ?buildingNumber, ?floor];
  final street = _truncate(
    streetParts.isEmpty
        ? '${coordinates.lat},${coordinates.lng}'
        : streetParts.join(', '),
    200,
  );

  return ShippingAddressModel(
    fullName: fullName,
    street: street,
    city: _cleanAddressValue(address.city) ?? 'Doha',
    postalCode: '00000',
    country: 'QA',
    phone: phone,
    coordinates: coordinates,
    zone: _cleanAddressValue(address.zone),
    buildingNumber: buildingNumber,
    floor: floor,
    label: label,
    landmarks: directions ?? _cleanAddressValue(address.landmarks),
  );
}

String _truncate(String value, int maxLength) {
  if (value.length <= maxLength) return value;

  // Avoid leaving an unpaired UTF-16 surrogate when the boundary lands in an
  // emoji. Backend max-length validation also counts UTF-16 code units.
  var end = maxLength;
  final lastCodeUnit = value.codeUnitAt(end - 1);
  final nextCodeUnit = value.codeUnitAt(end);
  final splitsSurrogatePair =
      lastCodeUnit >= 0xD800 &&
      lastCodeUnit <= 0xDBFF &&
      nextCodeUnit >= 0xDC00 &&
      nextCodeUnit <= 0xDFFF;
  if (splitsSurrogatePair) end--;

  return value.substring(0, end).trimRight();
}

String? _cleanAddressValue(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) return null;

  const placeholders = {'n/a', 'na', 'null', 'undefined', '-', '—', '.'};
  return placeholders.contains(normalized.toLowerCase()) ? null : normalized;
}
