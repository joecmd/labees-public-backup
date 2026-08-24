import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'update_payment_methods_request_model.g.dart';

@JsonSerializable()
class PaymentMethodItem {
  final PaymentMethodType type;
  final bool enabled;

  const PaymentMethodItem({required this.type, required this.enabled});

  factory PaymentMethodItem.fromJson(Map<String, dynamic> json) =>
      _$PaymentMethodItemFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentMethodItemToJson(this);
}

@JsonSerializable()
class UpdatePaymentMethodsRequestModel {
  final List<PaymentMethodItem> methods;

  const UpdatePaymentMethodsRequestModel({required this.methods});

  factory UpdatePaymentMethodsRequestModel.fromJson(
    Map<String, dynamic> json,
  ) => _$UpdatePaymentMethodsRequestModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$UpdatePaymentMethodsRequestModelToJson(this);
}
