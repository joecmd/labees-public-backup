import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/features/orders/data/models/order_json_helpers.dart';

part 'order_product_model.g.dart';

@JsonSerializable()
class OrderProductModel {
  final String id;
  final String name;
  final String? imagePath;

  const OrderProductModel({
    required this.id,
    required this.name,
    this.imagePath,
  });

  factory OrderProductModel.fromJson(Map<String, dynamic> json) {
    final imagePaths = json['imagePaths'];
    final imagePath = json['imagePath'] ??
        json['imageUrl'] ??
        (imagePaths is List && imagePaths.isNotEmpty ? imagePaths.first : null);
    return OrderProductModel(
      id: orderString(json['id'] ?? json['_id']),
      name: orderString(json['name'], fallback: 'Product'),
      imagePath: nullableOrderString(imagePath),
    );
  }

  Map<String, dynamic> toJson() => _$OrderProductModelToJson(this);
}
