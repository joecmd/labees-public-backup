// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkout_quote_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CheckoutQuoteModel _$CheckoutQuoteModelFromJson(Map<String, dynamic> json) =>
    CheckoutQuoteModel(
      subtotal: (json['subtotal'] as num).toDouble(),
      shippingCost: (json['shippingCost'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      freeShipping: json['freeShipping'] as bool,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      couponCode: json['couponCode'] as String?,
    );

CheckoutQuoteResponse _$CheckoutQuoteResponseFromJson(
  Map<String, dynamic> json,
) => CheckoutQuoteResponse(
  data: json['data'] == null
      ? null
      : CheckoutQuoteModel.fromJson(json['data'] as Map<String, dynamic>),
);
