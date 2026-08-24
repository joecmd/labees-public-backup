import 'package:json_annotation/json_annotation.dart';

part 'order_product_model.g.dart';

@JsonSerializable(createToJson: false)
class OrderProductModel {
  final String? id;
  final String? name;
  final String? imagePath;

  OrderProductModel({this.id, this.name, this.imagePath});

  factory OrderProductModel.fromJson(Map<String, dynamic> json) =>
      _$OrderProductModelFromJson(json);
}
