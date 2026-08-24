import 'package:json_annotation/json_annotation.dart';

part 'late_order_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class LateOrderRequestModel {
  final String? notes;

  LateOrderRequestModel({this.notes});

  factory LateOrderRequestModel.fromJson(Map<String, dynamic> json) =>
      _$LateOrderRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$LateOrderRequestModelToJson(this);
}
