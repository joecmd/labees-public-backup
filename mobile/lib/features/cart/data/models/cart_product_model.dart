import 'package:json_annotation/json_annotation.dart';

part 'cart_product_model.g.dart';

@JsonSerializable(createToJson: false)
class CartProductModel {
  final String? id;
  final String? name;
  final String? imagePath;

  CartProductModel({this.id, this.name, this.imagePath});

  factory CartProductModel.fromJson(Map<String, dynamic> json) =>
      _$CartProductModelFromJson(json);
}
