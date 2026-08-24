import 'package:json_annotation/json_annotation.dart';

part 'order_brand_model.g.dart';

@JsonSerializable(createToJson: false)
class OrderBrandModel {
  final String? id;
  final String? name;
  final String? imageUrl;

  OrderBrandModel({this.id, this.name, this.imageUrl});

  factory OrderBrandModel.fromJson(Map<String, dynamic> json) =>
      _$OrderBrandModelFromJson(json);
}
