import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/cart/data/models/cart_brand_model.dart';
import 'package:labees/features/cart/data/models/cart_item_model.dart';

part 'cart_brand_group_model.g.dart';

@JsonSerializable(createToJson: false)
class CartBrandGroupModel {
  final CartBrandModel? brand;
  final List<CartItemModel>? items;
  final double? subtotal;
  final double? shippingCost;
  final double? total;
  final int? itemCount;

  CartBrandGroupModel({
    this.brand,
    this.items,
    this.subtotal,
    this.shippingCost,
    this.total,
    this.itemCount,
  });

  factory CartBrandGroupModel.fromJson(Map<String, dynamic> json) =>
      _$CartBrandGroupModelFromJson(json);
}
