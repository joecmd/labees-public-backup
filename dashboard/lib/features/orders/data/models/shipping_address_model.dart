import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/features/orders/data/models/order_json_helpers.dart';

part 'shipping_address_model.g.dart';

@JsonSerializable()
class ShippingAddressModel {
  final String fullName;
  final String street;
  final String city;
  final String? postalCode;
  final String country;
  final String? phone;

  const ShippingAddressModel({
    required this.fullName,
    required this.street,
    required this.city,
    this.postalCode,
    required this.country,
    this.phone,
  });

  factory ShippingAddressModel.fromJson(Map<String, dynamic> json) =>
      ShippingAddressModel(
        fullName: orderString(json['fullName'] ?? json['name']),
        street: orderString(
          json['street'] ?? json['address'] ?? json['addressLine'],
          fallback: '—',
        ),
        city: orderString(
          json['city'] ?? json['district'] ?? json['zone'],
          fallback: 'Doha',
        ),
        postalCode: nullableOrderString(json['postalCode'] ?? json['zipCode']),
        country: orderString(json['country'], fallback: 'Qatar'),
        phone: nullableOrderString(json['phone'] ?? json['phoneNumber']),
      );

  Map<String, dynamic> toJson() => _$ShippingAddressModelToJson(this);
}
