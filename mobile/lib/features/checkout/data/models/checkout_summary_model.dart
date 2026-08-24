import 'package:json_annotation/json_annotation.dart';

part 'checkout_summary_model.g.dart';

@JsonSerializable(createToJson: false)
class CheckoutSummaryModel {
  final double subtotal;
  final double shipping;
  final double total;

  CheckoutSummaryModel({
    required this.subtotal,
    required this.shipping,
    required this.total,
  });

  factory CheckoutSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$CheckoutSummaryModelFromJson(json);
}
