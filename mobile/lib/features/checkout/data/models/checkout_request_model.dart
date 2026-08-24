import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/orders/data/models/shipping_address_model.dart';

part 'checkout_request_model.g.dart';

@JsonSerializable(createFactory: false, includeIfNull: false)
class CheckoutRequestModel {
  final String brandId;
  final ShippingAddressModel shippingAddress;
  final bool acceptPriceChanges;
  final String? couponCode;

  CheckoutRequestModel({
    required this.brandId,
    required this.shippingAddress,
    required this.acceptPriceChanges,
    this.couponCode,
  });

  Map<String, dynamic> toJson() => _$CheckoutRequestModelToJson(this);
}
