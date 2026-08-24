import 'package:json_annotation/json_annotation.dart';

import 'order_product_model.dart';
import 'variant_details_model.dart';

part 'order_item_model.g.dart';

@JsonSerializable(createToJson: false)
class OrderItemModel {
  final String? id;
  final OrderProductModel? product;
  final VariantDetailsModel? variantDetails;
  final int? quantity;
  final double? priceAtPurchase;
  final double? lineTotal;

  OrderItemModel({
    this.id,
    this.product,
    this.variantDetails,
    this.quantity,
    this.priceAtPurchase,
    this.lineTotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) =>
      _$OrderItemModelFromJson(json);
}
