import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/features/orders/data/models/order_json_helpers.dart';

part 'order_brand_model.g.dart';

@JsonSerializable()
class OrderBrandModel {
  final String id;
  final String name;

  const OrderBrandModel({required this.id, required this.name});

  factory OrderBrandModel.fromJson(Map<String, dynamic> json) =>
      OrderBrandModel(
        id: orderString(json['id'] ?? json['_id']),
        name: orderString(json['name'], fallback: 'Store'),
      );

  Map<String, dynamic> toJson() => _$OrderBrandModelToJson(this);
}
