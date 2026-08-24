import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/features/orders/data/models/order_json_helpers.dart';

part 'variant_details_model.g.dart';

@JsonSerializable()
class VariantDetailsModel {
  final String? size;
  final String? color;
  final String? colorHex;

  const VariantDetailsModel({this.size, this.color, this.colorHex});

  factory VariantDetailsModel.fromJson(Map<String, dynamic> json) =>
      VariantDetailsModel(
        size: nullableOrderString(json['size']),
        color: nullableOrderString(json['color']),
        colorHex: nullableOrderString(json['colorHex'] ?? json['colorHEX']),
      );

  Map<String, dynamic> toJson() => _$VariantDetailsModelToJson(this);
}
