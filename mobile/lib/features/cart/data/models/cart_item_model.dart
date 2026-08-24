import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/cart/data/models/cart_product_model.dart';
import 'package:labees/features/cart/data/models/cart_measurements_model.dart';
import 'package:labees/features/cart/data/models/cart_variant_details_model.dart';

part 'cart_item_model.g.dart';

@JsonSerializable(createToJson: false)
class CartItemModel {
  final String? id;
  final CartProductModel? product;
  final int? variantIndex;
  final CartVariantDetailsModel? variantDetails;
  final CartMeasurementsModel? measurements;
  final int? quantity;
  final double? unitPrice;
  final double? priceAtAdd;
  final bool? priceChanged;
  final double? lineTotal;
  final bool? inStock;
  final int? availableStock;

  CartItemModel({
    this.id,
    this.product,
    this.variantIndex,
    this.variantDetails,
    this.measurements,
    this.quantity,
    this.unitPrice,
    this.priceAtAdd,
    this.priceChanged,
    this.lineTotal,
    this.inStock,
    this.availableStock,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) =>
      _$CartItemModelFromJson(json);
}
