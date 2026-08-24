import 'package:json_annotation/json_annotation.dart';

part 'cart_variant_details_model.g.dart';

@JsonSerializable(createToJson: false)
class CartVariantDetailsModel {
  final String? size;
  final String? color;
  final String? colorHex;

  CartVariantDetailsModel({this.size, this.color, this.colorHex});

  factory CartVariantDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$CartVariantDetailsModelFromJson(json);
}
