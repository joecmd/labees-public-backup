import 'package:json_annotation/json_annotation.dart';

part 'cart_brand_model.g.dart';

@JsonSerializable(createToJson: false)
class CartBrandModel {
  final String? id;
  final String? name;
  final String? imageUrl;

  CartBrandModel({this.id, this.name, this.imageUrl});

  factory CartBrandModel.fromJson(Map<String, dynamic> json) =>
      _$CartBrandModelFromJson(json);
}
