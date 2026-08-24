// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_payment_methods_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentMethodItem _$PaymentMethodItemFromJson(Map<String, dynamic> json) =>
    PaymentMethodItem(
      type: $enumDecode(_$PaymentMethodTypeEnumMap, json['type']),
      enabled: json['enabled'] as bool,
    );

Map<String, dynamic> _$PaymentMethodItemToJson(PaymentMethodItem instance) =>
    <String, dynamic>{
      'type': _$PaymentMethodTypeEnumMap[instance.type]!,
      'enabled': instance.enabled,
    };

const _$PaymentMethodTypeEnumMap = {
  PaymentMethodType.creditCard: 'credit_card',
  PaymentMethodType.applePay: 'apple_pay',
  PaymentMethodType.cashOnDelivery: 'cash_on_delivery',
};

UpdatePaymentMethodsRequestModel _$UpdatePaymentMethodsRequestModelFromJson(
  Map<String, dynamic> json,
) => UpdatePaymentMethodsRequestModel(
  methods: (json['methods'] as List<dynamic>)
      .map((e) => PaymentMethodItem.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$UpdatePaymentMethodsRequestModelToJson(
  UpdatePaymentMethodsRequestModel instance,
) => <String, dynamic>{'methods': instance.methods};
