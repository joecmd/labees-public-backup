import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/addresses/data/models/coordinates_model.dart';

part 'shipping_address_model.g.dart';

@JsonSerializable(includeIfNull: false)
class ShippingAddressModel {
  final String? fullName;
  final String? street;
  final String? city;
  final String? postalCode;
  final String? country;
  final String? phone;
  // Delivery coordinates (Stage 2.1) — the ShipBee dropoff point.
  final CoordinatesModel? coordinates;
  final String? zone;
  final String? buildingNumber;
  final String? floor;
  final String? label;
  final String? landmarks;

  ShippingAddressModel({
    this.fullName,
    this.street,
    this.city,
    this.postalCode,
    this.country,
    this.phone,
    this.coordinates,
    this.zone,
    this.buildingNumber,
    this.floor,
    this.label,
    this.landmarks,
  });

  factory ShippingAddressModel.fromJson(Map<String, dynamic> json) =>
      _$ShippingAddressModelFromJson(json);

  Map<String, dynamic> toJson() => _$ShippingAddressModelToJson(this);

  /// Human-readable address line. Strips placeholder junk ("N/A", "null", "-",
  /// etc.) and joins only the non-empty parts, so a null/blank field never
  /// leaks a stray "N/A" or a trailing comma to the customer. Returns empty
  /// when nothing usable is stored — callers decide the fallback.
  String get formatted {
    const junk = {'n/a', 'na', 'null', 'undefined', '-', '—', '.'};
    String? clean(String? v) {
      final t = v?.trim();
      if (t == null || t.isEmpty || junk.contains(t.toLowerCase())) return null;
      return t;
    }

    return [street, city, postalCode, country]
        .map(clean)
        .where((p) => p != null)
        .join(', ');
  }
}
