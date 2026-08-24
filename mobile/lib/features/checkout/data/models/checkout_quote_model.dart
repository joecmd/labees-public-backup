import 'package:json_annotation/json_annotation.dart';

part 'checkout_quote_model.g.dart';

@JsonSerializable(createToJson: false)
class CheckoutQuoteModel {
  final double subtotal;
  final double shippingCost;
  final double total;
  final bool freeShipping;
  @JsonKey(defaultValue: 0)
  final double discount;
  final String? couponCode;

  const CheckoutQuoteModel({
    required this.subtotal,
    required this.shippingCost,
    required this.total,
    required this.freeShipping,
    this.discount = 0,
    this.couponCode,
  });

  factory CheckoutQuoteModel.fromJson(Map<String, dynamic> json) =>
      _$CheckoutQuoteModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class CheckoutQuoteResponse {
  final CheckoutQuoteModel? data;

  const CheckoutQuoteResponse({this.data});

  factory CheckoutQuoteResponse.fromJson(Map<String, dynamic> json) =>
      _$CheckoutQuoteResponseFromJson(json);
}
