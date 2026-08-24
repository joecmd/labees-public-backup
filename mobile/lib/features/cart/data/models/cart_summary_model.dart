import 'package:json_annotation/json_annotation.dart';

part 'cart_summary_model.g.dart';

@JsonSerializable(createToJson: false)
class CartSummaryModel {
  final int? totalItems;
  final double? grandTotal;
  final int? totalBrands;
  final bool? priceChangesDetected;

  CartSummaryModel({
    this.totalItems,
    this.grandTotal,
    this.totalBrands,
    this.priceChangesDetected,
  });

  factory CartSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$CartSummaryModelFromJson(json);
}
