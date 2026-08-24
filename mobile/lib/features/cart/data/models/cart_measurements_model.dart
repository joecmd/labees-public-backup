import 'package:json_annotation/json_annotation.dart';

part 'cart_measurements_model.g.dart';

@JsonSerializable(includeIfNull: false)
class CartMeasurementsModel {
  final Map<String, String> values;
  final String? notes;

  const CartMeasurementsModel({required this.values, this.notes});

  factory CartMeasurementsModel.fromJson(Map<String, dynamic> json) =>
      _$CartMeasurementsModelFromJson(json);

  Map<String, dynamic> toJson() => _$CartMeasurementsModelToJson(this);
}
