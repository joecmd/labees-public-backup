import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/cart/data/models/cart_measurements_model.dart';

part 'add_to_cart_request_model.g.dart';

@JsonSerializable(
  createFactory: false,
  includeIfNull: false,
  explicitToJson: true,
)
class AddToCartRequestModel {
  final String productId;
  final int? variantIndex;
  final int quantity;
  final CartMeasurementsModel? measurements;

  AddToCartRequestModel({
    required this.productId,
    this.variantIndex,
    required this.quantity,
    this.measurements,
  });

  Map<String, dynamic> toJson() => _$AddToCartRequestModelToJson(this);
}
