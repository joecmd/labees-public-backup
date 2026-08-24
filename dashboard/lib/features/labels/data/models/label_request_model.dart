import 'package:json_annotation/json_annotation.dart';

part 'label_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class LabelRequestModel {
  final String name;

  const LabelRequestModel({required this.name});

  Map<String, dynamic> toJson() => _$LabelRequestModelToJson(this);
}
