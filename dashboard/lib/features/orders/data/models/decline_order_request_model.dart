import 'package:json_annotation/json_annotation.dart';

part 'decline_order_request_model.g.dart';

/// Body for the vendor "decline order" action. Reason/comments are optional
/// (e.g. reason: "out_of_stock"). See backend declineOrderSchema.
@JsonSerializable(includeIfNull: false)
class DeclineOrderRequestModel {
  final String? reason;
  final String? comments;

  const DeclineOrderRequestModel({this.reason, this.comments});

  factory DeclineOrderRequestModel.fromJson(Map<String, dynamic> json) =>
      _$DeclineOrderRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$DeclineOrderRequestModelToJson(this);
}
