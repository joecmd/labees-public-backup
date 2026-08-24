import 'package:json_annotation/json_annotation.dart';

part 'variant_details_model.g.dart';

@JsonSerializable(createToJson: false)
class VariantDetailsModel {
  final String? size;
  final String? color;
  final String? colorHex;

  VariantDetailsModel({this.size, this.color, this.colorHex});

  factory VariantDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$VariantDetailsModelFromJson(json);
}
