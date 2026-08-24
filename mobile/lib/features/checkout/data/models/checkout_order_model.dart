import 'package:json_annotation/json_annotation.dart';

part 'checkout_order_model.g.dart';

@JsonSerializable(createToJson: false)
class CheckoutOrderModel {
  final String? id;
  final String? trackingId;

  CheckoutOrderModel({this.id, this.trackingId});

  factory CheckoutOrderModel.fromJson(Map<String, dynamic> json) =>
      _$CheckoutOrderModelFromJson(json);
}
